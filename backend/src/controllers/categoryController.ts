import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';

// Get all categories
export const getAllCategories = async (req: Request, res: Response) => {
  try {
    const [categories] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM categories ORDER BY nama_kategori ASC'
    );

    return successResponse(res, 'Data kategori berhasil diambil', categories);
  } catch (error) {
    console.error('Get categories error:', error);
    return errorResponse(res, 'Gagal mengambil data kategori', null, 500);
  }
};

// Get category by ID
export const getCategoryById = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    const [categories] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM categories WHERE id = ?',
      [id]
    );

    if (categories.length === 0) {
      return errorResponse(res, 'Kategori tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Data kategori berhasil diambil', categories[0]);
  } catch (error) {
    console.error('Get category by ID error:', error);
    return errorResponse(res, 'Gagal mengambil data kategori', null, 500);
  }
};

// Create category (Admin)
export const createCategory = async (req: Request, res: Response) => {
  try {
    const { nama_kategori, deskripsi } = req.body;

    const [result] = await pool.query<ResultSetHeader>(
      'INSERT INTO categories (nama_kategori, deskripsi) VALUES (?, ?)',
      [nama_kategori, deskripsi || null]
    );

    const [newCategory] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM categories WHERE id = ?',
      [result.insertId]
    );

    return successResponse(res, 'Kategori berhasil ditambahkan', newCategory[0], 201);
  } catch (error) {
    console.error('Create category error:', error);
    return errorResponse(res, 'Gagal menambahkan kategori', null, 500);
  }
};

// Update category (Admin)
export const updateCategory = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const { nama_kategori, deskripsi } = req.body;

    await pool.query(
      'UPDATE categories SET nama_kategori = ?, deskripsi = ? WHERE id = ?',
      [nama_kategori, deskripsi || null, id]
    );

    const [updatedCategory] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM categories WHERE id = ?',
      [id]
    );

    return successResponse(res, 'Kategori berhasil diupdate', updatedCategory[0]);
  } catch (error) {
    console.error('Update category error:', error);
    return errorResponse(res, 'Gagal mengupdate kategori', null, 500);
  }
};

// Delete category (Admin)
export const deleteCategory = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    await pool.query('DELETE FROM categories WHERE id = ?', [id]);

    return successResponse(res, 'Kategori berhasil dihapus', null);
  } catch (error) {
    console.error('Delete category error:', error);
    return errorResponse(res, 'Gagal menghapus kategori', null, 500);
  }
};
