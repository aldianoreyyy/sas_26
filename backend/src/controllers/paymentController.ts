import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';
import { getTableColumns } from '../utils/databaseSchema';
import path from 'path';
import { AuthRequest } from '../types';

// Create payment
export const createPayment = async (req: Request, res: Response) => {
  try {
    const { rental_id, metode_pembayaran } = req.body;
    const bukti_pembayaran = req.file
      ? req.file.filename
      : req.body.bukti_pembayaran;

    if (!rental_id || !metode_pembayaran) {
      return errorResponse(res, 'Data tidak lengkap', null, 400);
    }

    // Check if rental exists and belongs to user
    const [rentals] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM rentals WHERE id = ? AND user_id = ?',
      [rental_id, (req as any).user.id]
    );

    if (rentals.length === 0) {
      return errorResponse(res, 'Rental tidak ditemukan', null, 404);
    }

    // Create payment
    const [result] = await pool.query<ResultSetHeader>(
      `INSERT INTO payments (rental_id, metode_pembayaran, bukti_pembayaran, status_pembayaran) 
       VALUES (?, ?, ?, 'menunggu')`,
      [rental_id, metode_pembayaran, bukti_pembayaran || '']
    );

    // Update rental status
    await pool.query(
      'UPDATE rentals SET status_pesanan = ? WHERE id = ?',
      ['menunggu_verifikasi', rental_id]
    );

    const [newPayment] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM payments WHERE id = ?',
      [result.insertId]
    );
    if (req.file) {
      newPayment[0].bukti_pembayaran = `/api/payments/${result.insertId}/proof`;
    }

    return successResponse(res, 'Payment berhasil dibuat', newPayment[0], 201);
  } catch (error) {
    console.error('Create payment error:', error);
    return errorResponse(res, 'Gagal membuat payment', null, 500);
  }
};

export const getPaymentProof = async (req: Request, res: Response) => {
  try {
    const authRequest = req as AuthRequest;
    if (!authRequest.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    const [payments] = await pool.query<RowDataPacket[]>(
      `SELECT p.bukti_pembayaran, r.user_id
       FROM payments p
       JOIN rentals r ON p.rental_id = r.id
       WHERE p.id = ?`,
      [req.params.id]
    );
    if (
      payments.length === 0 ||
      (authRequest.user.role !== 'admin' &&
        payments[0].user_id !== authRequest.user.id)
    ) {
      return errorResponse(res, 'Bukti pembayaran tidak ditemukan', null, 404);
    }

    const filename = path.basename(String(payments[0].bukti_pembayaran || ''));
    if (!filename) {
      return errorResponse(res, 'Bukti pembayaran tidak ditemukan', null, 404);
    }

    const proofPath = path.resolve(__dirname, '../../uploads/payments', filename);
    return res.sendFile(proofPath, (error) => {
      if (error && !res.headersSent) {
        errorResponse(res, 'Bukti pembayaran tidak ditemukan', null, 404);
      }
    });
  } catch (error) {
    console.error('Get payment proof error:', error);
    return errorResponse(res, 'Gagal mengambil bukti pembayaran', null, 500);
  }
};

// Get payment by rental ID
export const getPaymentByRentalId = async (req: Request, res: Response) => {
  try {
    const { rentalId } = req.params;

    const [payments] = await pool.query<RowDataPacket[]>(
      `SELECT p.* FROM payments p
       JOIN rentals r ON p.rental_id = r.id
       WHERE p.rental_id = ? AND (r.user_id = ? OR ? = 'admin')`,
      [rentalId, (req as any).user.id, (req as any).user.role]
    );

    if (payments.length === 0) {
      return errorResponse(res, 'Payment tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Payment berhasil diambil', payments[0]);
  } catch (error) {
    console.error('Get payment error:', error);
    return errorResponse(res, 'Gagal mengambil payment', null, 500);
  }
};

// Get all payments (Admin)
export const getAllPayments = async (req: Request, res: Response) => {
  try {
    const paymentColumns = await getTableColumns('payments');
    const orderColumn = paymentColumns.has('created_at')
      ? 'p.created_at'
      : 'p.tanggal_pembayaran';
    const [payments] = await pool.query<RowDataPacket[]>(`
      SELECT p.*, r.id as rental_id, r.total_harga, u.nama as user_name
      FROM payments p
      JOIN rentals r ON p.rental_id = r.id
      JOIN users u ON r.user_id = u.id
      ORDER BY ${orderColumn} DESC
    `);

    return successResponse(res, 'Data payment berhasil diambil', payments);
  } catch (error) {
    console.error('Get all payments error:', error);
    return errorResponse(res, 'Gagal mengambil data payment', null, 500);
  }
};

// Verify payment (Admin)
export const verifyPayment = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const status = req.body.status ?? req.body.status_pembayaran;
    const { catatan } = req.body;
    const adminId = (req as any).user.id;

    if (!['disetujui', 'ditolak'].includes(status)) {
      return errorResponse(res, 'Status tidak valid', null, 400);
    }

    const paymentColumns = await getTableColumns('payments');
    const assignments = ['status_pembayaran = ?'];
    const values: Array<string | number> = [status];
    if (paymentColumns.has('verified_at')) {
      assignments.push('verified_at = NOW()');
    }
    if (paymentColumns.has('verified_by')) {
      assignments.push('verified_by = ?');
      values.push(adminId);
    }
    if (paymentColumns.has('catatan')) {
      assignments.push('catatan = ?');
      values.push(catatan || '');
    }
    values.push(Number(id));
    const [result] = await pool.query<ResultSetHeader>(
      `UPDATE payments SET ${assignments.join(', ')} WHERE id = ?`,
      values
    );

    if (result.affectedRows === 0) {
      const [existingPayment] = await pool.query<RowDataPacket[]>(
        'SELECT id FROM payments WHERE id = ?',
        [id]
      );
      if (existingPayment.length === 0) {
        return errorResponse(res, 'Pembayaran tidak ditemukan', null, 404);
      }
    }

    // Get payment details
    const [payments] = await pool.query<RowDataPacket[]>(
      'SELECT rental_id FROM payments WHERE id = ?',
      [id]
    );

    if (payments.length > 0) {
      const rentalStatus = status === 'disetujui' ? 'dikonfirmasi' : 'dibatalkan';
      await pool.query(
        'UPDATE rentals SET status_pesanan = ? WHERE id = ?',
        [rentalStatus, payments[0].rental_id]
      );
    }

    return successResponse(res, 'Payment berhasil diverifikasi', null);
  } catch (error) {
    console.error('Verify payment error:', error);
    return errorResponse(res, 'Gagal memverifikasi payment', null, 500);
  }
};
