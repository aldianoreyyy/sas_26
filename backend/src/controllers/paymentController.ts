import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';

// Create payment
export const createPayment = async (req: Request, res: Response) => {
  try {
    const { rental_id, metode_pembayaran, bukti_pembayaran } = req.body;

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

    return successResponse(res, 'Payment berhasil dibuat', newPayment[0], 201);
  } catch (error) {
    console.error('Create payment error:', error);
    return errorResponse(res, 'Gagal membuat payment', null, 500);
  }
};

// Get payment by rental ID
export const getPaymentByRentalId = async (req: Request, res: Response) => {
  try {
    const { rentalId } = req.params;

    const [payments] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM payments WHERE rental_id = ?',
      [rentalId]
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
    const [payments] = await pool.query<RowDataPacket[]>(`
      SELECT p.*, r.id as rental_id, r.total_harga, u.nama as user_name
      FROM payments p
      JOIN rentals r ON p.rental_id = r.id
      JOIN users u ON r.user_id = u.id
      ORDER BY p.created_at DESC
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
    const { status, catatan } = req.body;
    const adminId = (req as any).user.id;

    if (!['disetujui', 'ditolak'].includes(status)) {
      return errorResponse(res, 'Status tidak valid', null, 400);
    }

    // Update payment
    await pool.query(
      `UPDATE payments 
       SET status_pembayaran = ?, verified_at = NOW(), verified_by = ?, catatan = ?
       WHERE id = ?`,
      [status, adminId, catatan || '', id]
    );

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
