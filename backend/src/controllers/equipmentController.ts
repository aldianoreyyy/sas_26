import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';

// Get all equipment
export const getAllEquipment = async (req: Request, res: Response) => {
  try {
    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT e.*, c.nama_kategori 
      FROM equipment e
      LEFT JOIN categories c ON e.kategori_id = c.id
      ORDER BY e.created_at DESC
    `);

    return successResponse(res, 'Data alat berhasil diambil', equipment);
  } catch (error) {
    console.error('Get equipment error:', error);
    return errorResponse(res, 'Gagal mengambil data alat', null, 500);
  }
};

// Get equipment by ID
export const getEquipmentById = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT e.*, c.nama_kategori 
      FROM equipment e
      LEFT JOIN categories c ON e.kategori_id = c.id
      WHERE e.id = ?
    `, [id]);

    if (equipment.length === 0) {
      return errorResponse(res, 'Alat tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Data alat berhasil diambil', equipment[0]);
  } catch (error) {
    console.error('Get equipment by ID error:', error);
    return errorResponse(res, 'Gagal mengambil data alat', null, 500);
  }
};

// Search equipment
export const searchEquipment = async (req: Request, res: Response) => {
  try {
    const { q } = req.query;

    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT e.*, c.nama_kategori 
      FROM equipment e
      LEFT JOIN categories c ON e.kategori_id = c.id
      WHERE e.nama_alat LIKE ? OR e.deskripsi LIKE ?
      ORDER BY e.created_at DESC
    `, [`%${q}%`, `%${q}%`]);

    return successResponse(res, 'Pencarian berhasil', equipment);
  } catch (error) {
    console.error('Search equipment error:', error);
    return errorResponse(res, 'Gagal mencari alat', null, 500);
  }
};

// Get equipment by category
export const getEquipmentByCategory = async (req: Request, res: Response) => {
  try {
    const { categoryId } = req.params;

    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT e.*, c.nama_kategori 
      FROM equipment e
      LEFT JOIN categories c ON e.kategori_id = c.id
      WHERE e.kategori_id = ?
      ORDER BY e.created_at DESC
    `, [categoryId]);

    return successResponse(res, 'Data alat berhasil diambil', equipment);
  } catch (error) {
    console.error('Get equipment by category error:', error);
    return errorResponse(res, 'Gagal mengambil data alat', null, 500);
  }
};

// Create equipment (Admin)
export const createEquipment = async (req: Request, res: Response) => {
  try {
    const { nama_alat, deskripsi, harga_sewa, stok, kategori_id } = req.body;
    const gambar = req.file ? `/uploads/${req.file.filename}` : '';

    const [result] = await pool.query<ResultSetHeader>(
      `INSERT INTO equipment (nama_alat, deskripsi, harga_sewa, stok, gambar, kategori_id) 
       VALUES (?, ?, ?, ?, ?, ?)`,
      [nama_alat, deskripsi, harga_sewa, stok, gambar, kategori_id]
    );

    const [newEquipment] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM equipment WHERE id = ?',
      [result.insertId]
    );

    return successResponse(res, 'Alat berhasil ditambahkan', newEquipment[0], 201);
  } catch (error) {
    console.error('Create equipment error:', error);
    return errorResponse(res, 'Gagal menambahkan alat', null, 500);
  }
};

// Update equipment (Admin)
export const updateEquipment = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const { nama_alat, deskripsi, harga_sewa, stok, kategori_id } = req.body;
    
    let gambar = req.body.gambar; // Keep old image if no new upload
    if (req.file) {
      gambar = `/uploads/${req.file.filename}`;
    }

    await pool.query(
      `UPDATE equipment 
       SET nama_alat = ?, deskripsi = ?, harga_sewa = ?, stok = ?, gambar = ?, kategori_id = ?
       WHERE id = ?`,
      [nama_alat, deskripsi, harga_sewa, stok, gambar, kategori_id, id]
    );

    const [updatedEquipment] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM equipment WHERE id = ?',
      [id]
    );

    return successResponse(res, 'Alat berhasil diupdate', updatedEquipment[0]);
  } catch (error) {
    console.error('Update equipment error:', error);
    return errorResponse(res, 'Gagal mengupdate alat', null, 500);
  }
};

// Delete equipment (Admin)
export const deleteEquipment = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    await pool.query('DELETE FROM equipment WHERE id = ?', [id]);

    return successResponse(res, 'Alat berhasil dihapus', null);
  } catch (error) {
    console.error('Delete equipment error:', error);
    return errorResponse(res, 'Gagal menghapus alat', null, 500);
  }
};
