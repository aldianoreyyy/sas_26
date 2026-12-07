import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';
import { getTableColumns } from '../utils/databaseSchema';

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
    if (typeof nama_kategori !== 'string' || !nama_kategori.trim()) {
      return errorResponse(res, 'Nama kategori wajib diisi', null, 400);
    }

    const categoryColumns = await getTableColumns('categories');
    const insertFields: Array<{ column: string; value: string | null }> = [
      { column: 'nama_kategori', value: nama_kategori.trim() },
    ];
    if (categoryColumns.has('deskripsi')) {
      insertFields.push({ column: 'deskripsi', value: deskripsi || null });
    }

    const [result] = await pool.query<ResultSetHeader>(
      `INSERT INTO categories (${insertFields.map(({ column }) => column).join(', ')})
       VALUES (${insertFields.map(() => '?').join(', ')})`,
      insertFields.map(({ value }) => value)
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
    if (typeof nama_kategori !== 'string' || !nama_kategori.trim()) {
      return errorResponse(res, 'Nama kategori wajib diisi', null, 400);
    }

    const categoryColumns = await getTableColumns('categories');
    const updates: Array<{ column: string; value: string | null }> = [
      { column: 'nama_kategori', value: nama_kategori.trim() },
    ];
    if (categoryColumns.has('deskripsi')) {
      updates.push({ column: 'deskripsi', value: deskripsi || null });
    }

    await pool.query(
      `UPDATE categories SET ${updates.map(({ column }) => `${column} = ?`).join(', ')} WHERE id = ?`,
      [...updates.map(({ value }) => value), id]
    );

    const [updatedCategory] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM categories WHERE id = ?',
      [id]
    );

    if (updatedCategory.length === 0) {
      return errorResponse(res, 'Kategori tidak ditemukan', null, 404);
    }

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

    const [result] = await pool.query<ResultSetHeader>(
      'DELETE FROM categories WHERE id = ?',
      [id]
    );

    if (result.affectedRows === 0) {
      return errorResponse(res, 'Kategori tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Kategori berhasil dihapus', null);
  } catch (error) {
    console.error('Delete category error:', error);
    return errorResponse(res, 'Gagal menghapus kategori', null, 500);
  }
};
