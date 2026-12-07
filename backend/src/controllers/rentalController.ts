import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';
import { AuthRequest } from '../types';

export const getRentalDetails = async (req: AuthRequest, res: Response) => {
  try {
    const rentalId = Number(req.query.rental_id);
    if (!Number.isInteger(rentalId) || rentalId <= 0) {
      return errorResponse(res, 'ID rental tidak valid', null, 400);
    }

    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    const ownerFilter = req.user.role === 'admin' ? '' : ' AND r.user_id = ?';
    const parameters: number[] = [rentalId];
    if (req.user.role !== 'admin') {
      parameters.push(req.user.id);
    }

    const [details] = await pool.query<RowDataPacket[]>(
      `SELECT rd.*, e.nama_alat, e.gambar AS gambar_alat
       FROM rental_details rd
       JOIN rentals r ON r.id = rd.rental_id
       LEFT JOIN equipment e ON e.id = rd.equipment_id
       WHERE rd.rental_id = ?${ownerFilter}
       ORDER BY rd.id`,
      parameters
    );

    return successResponse(res, 'Detail rental berhasil diambil', details);
  } catch (error) {
    console.error('Get rental details error:', error);
    return errorResponse(res, 'Gagal mengambil detail rental', null, 500);
  }
};

// Get user's rentals
export const getUserRentals = async (req: Request, res: Response) => {
  try {
    const userId = (req as any).user.id;

    const [rentals] = await pool.query<RowDataPacket[]>(`
      SELECT r.*, 
        GROUP_CONCAT(
          CONCAT(e.nama_alat, '|', rd.jumlah, '|', rd.harga_sewa, '|', e.gambar)
          SEPARATOR ';;'
        ) as items
      FROM rentals r
      LEFT JOIN rental_details rd ON r.id = rd.rental_id
      LEFT JOIN equipment e ON rd.equipment_id = e.id
      WHERE r.user_id = ?
      GROUP BY r.id
      ORDER BY r.created_at DESC
    `, [userId]);

    return successResponse(res, 'Riwayat rental berhasil diambil', rentals);
  } catch (error) {
    console.error('Get user rentals error:', error);
    return errorResponse(res, 'Gagal mengambil riwayat rental', null, 500);
  }
};

// Get rental by ID
export const getRentalById = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const userId = (req as any).user.id;

    const [rentals] = await pool.query<RowDataPacket[]>(`
      SELECT r.*, 
        GROUP_CONCAT(
          CONCAT(e.id, '|', e.nama_alat, '|', rd.jumlah, '|', rd.harga_sewa, '|', e.gambar)
          SEPARATOR ';;'
        ) as items
      FROM rentals r
      LEFT JOIN rental_details rd ON r.id = rd.rental_id
      LEFT JOIN equipment e ON rd.equipment_id = e.id
      WHERE r.id = ? AND r.user_id = ?
      GROUP BY r.id
    `, [id, userId]);

    if (rentals.length === 0) {
      return errorResponse(res, 'Rental tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Detail rental berhasil diambil', rentals[0]);
  } catch (error) {
    console.error('Get rental by ID error:', error);
    return errorResponse(res, 'Gagal mengambil detail rental', null, 500);
  }
};

// Create rental
export const createRental = async (req: Request, res: Response) => {
  const connection = await pool.getConnection();
  
  try {
    const userId = (req as any).user.id;
    const { tanggal_mulai, tanggal_selesai, items } = req.body;

    // Validasi
    if (!tanggal_mulai || !tanggal_selesai || !items || items.length === 0) {
      return errorResponse(res, 'Data tidak lengkap', null, 400);
    }

    await connection.beginTransaction();

    // Calculate total
    let totalHarga = 0;
    const tanggalMulai = new Date(tanggal_mulai);
    const tanggalSelesai = new Date(tanggal_selesai);
    const durasi = Math.ceil((tanggalSelesai.getTime() - tanggalMulai.getTime()) / (1000 * 60 * 60 * 24));

    for (const item of items) {
      totalHarga += item.jumlah * item.harga_sewa * durasi;
    }

    // Create rental
    const [rentalResult] = await connection.query<ResultSetHeader>(
      `INSERT INTO rentals (user_id, tanggal_mulai, tanggal_selesai, total_harga, status_pesanan) 
       VALUES (?, ?, ?, ?, 'menunggu_pembayaran')`,
      [userId, tanggal_mulai, tanggal_selesai, totalHarga]
    );

    const rentalId = rentalResult.insertId;

    // Create rental details
    for (const item of items) {
      const subtotal = item.jumlah * item.harga_sewa * durasi;
      await connection.query(
        `INSERT INTO rental_details (rental_id, equipment_id, jumlah, harga_sewa, subtotal) 
         VALUES (?, ?, ?, ?, ?)`,
        [rentalId, item.equipment_id, item.jumlah, item.harga_sewa, subtotal]
      );

      // Update stock
      await connection.query(
        'UPDATE equipment SET stok = stok - ? WHERE id = ?',
        [item.jumlah, item.equipment_id]
      );
    }

    await connection.commit();

    // Get created rental
    const [newRental] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM rentals WHERE id = ?',
      [rentalId]
    );

    return successResponse(res, 'Rental berhasil dibuat', newRental[0], 201);
  } catch (error) {
    await connection.rollback();
    console.error('Create rental error:', error);
    return errorResponse(res, 'Gagal membuat rental', null, 500);
  } finally {
    connection.release();
  }
};

// Get all rentals (Admin)
export const getAllRentals = async (req: Request, res: Response) => {
  try {
    const [rentals] = await pool.query<RowDataPacket[]>(`
      SELECT r.*, u.nama as user_name, u.email as user_email,
        GROUP_CONCAT(
          CONCAT(e.nama_alat, '|', rd.jumlah, '|', rd.harga_sewa)
          SEPARATOR ';;'
        ) as items
      FROM rentals r
      LEFT JOIN users u ON r.user_id = u.id
      LEFT JOIN rental_details rd ON r.id = rd.rental_id
      LEFT JOIN equipment e ON rd.equipment_id = e.id
      GROUP BY r.id
      ORDER BY r.created_at DESC
    `);

    return successResponse(res, 'Data rental berhasil diambil', rentals);
  } catch (error) {
    console.error('Get all rentals error:', error);
    return errorResponse(res, 'Gagal mengambil data rental', null, 500);
  }
};

// Update rental status (Admin)
export const updateRentalStatus = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const status = req.body.status ?? req.body.status_pesanan;
    const authRequest = req as AuthRequest;
    if (!authRequest.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    if (
      authRequest.user.role !== 'admin' &&
      status !== 'dibatalkan'
    ) {
      return errorResponse(res, 'Akses ditolak', null, 403);
    }

    const validStatus = [
      'menunggu_pembayaran',
      'menunggu_verifikasi',
      'dikonfirmasi',
      'sedang_disewa',
      'menunggu_pengembalian',
      'selesai',
      'dibatalkan'
    ];

    if (!validStatus.includes(status)) {
      return errorResponse(res, 'Status tidak valid', null, 400);
    }

    const parameters: Array<string | number> = [status, id];
    const ownerFilter =
      authRequest.user.role === 'admin' ? '' : ' AND user_id = ?';
    if (authRequest.user.role !== 'admin') {
      parameters.push(authRequest.user.id);
    }

    await pool.query<ResultSetHeader>(
      `UPDATE rentals SET status_pesanan = ? WHERE id = ?${ownerFilter}`,
      parameters
    );

    const rentalLookup =
      authRequest.user.role === 'admin'
        ? { query: 'SELECT * FROM rentals WHERE id = ?', parameters: [id] }
        : {
            query: 'SELECT * FROM rentals WHERE id = ? AND user_id = ?',
            parameters: [id, authRequest.user.id],
          };
    const [updatedRental] = await pool.query<RowDataPacket[]>(
      rentalLookup.query,
      rentalLookup.parameters
    );

    if (updatedRental.length === 0) {
      return errorResponse(res, 'Rental tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Status rental berhasil diupdate', updatedRental[0]);
  } catch (error) {
    console.error('Update rental status error:', error);
    return errorResponse(res, 'Gagal mengupdate status rental', null, 500);
  }
};
