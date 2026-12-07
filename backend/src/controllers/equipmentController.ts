import { Request, Response } from 'express';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { RowDataPacket, ResultSetHeader } from 'mysql2';
import { getTableColumns } from '../utils/databaseSchema';

const getEquipmentQuery = async () => {
  const columns = await getTableColumns('equipment');
  const categoryColumn = columns.has('kategori_id')
    ? 'kategori_id'
    : columns.has('category_id')
      ? 'category_id'
      : null;

  if (!categoryColumn) {
    throw new Error('Equipment table has no category ID column');
  }

  return {
    categoryColumn,
    orderBy: columns.has('created_at') ? 'e.created_at DESC' : 'e.id DESC',
    select: `e.*, e.${categoryColumn} AS kategori_id, c.nama_kategori`,
  };
};

const getEquipmentRows = async () => {
  const query = await getEquipmentQuery();
  const [equipment] = await pool.query<RowDataPacket[]>(`
    SELECT ${query.select}
    FROM equipment e
    LEFT JOIN categories c ON e.${query.categoryColumn} = c.id
    ORDER BY ${query.orderBy}
  `);
  return equipment;
};

// Get all equipment
export const getAllEquipment = async (_req: Request, res: Response) => {
  try {
    const equipment = await getEquipmentRows();
    return successResponse(res, 'Data alat berhasil diambil', equipment);
  } catch (error) {
    console.error('Get equipment error:', error);
    return errorResponse(res, 'Gagal mengambil data alat', null, 500);
  }
};

export const getKatalog = async (_req: Request, res: Response) => {
  try {
    const equipment = await getEquipmentRows();
    return successResponse(res, 'Data katalog berhasil diambil', equipment);
  } catch (error) {
    console.error('Get catalog error:', error);
    return errorResponse(res, 'Terjadi kesalahan pada server', null, 500);
  }
};

// Get equipment by ID
export const getEquipmentById = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const query = await getEquipmentQuery();

    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT ${query.select}
      FROM equipment e
      LEFT JOIN categories c ON e.${query.categoryColumn} = c.id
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
    const q = String(req.query.q ?? '').trim();
    const query = await getEquipmentQuery();

    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT ${query.select}
      FROM equipment e
      LEFT JOIN categories c ON e.${query.categoryColumn} = c.id
      WHERE e.nama_alat LIKE ? OR e.deskripsi LIKE ?
      ORDER BY ${query.orderBy}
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
    const query = await getEquipmentQuery();

    const [equipment] = await pool.query<RowDataPacket[]>(`
      SELECT ${query.select}
      FROM equipment e
      LEFT JOIN categories c ON e.${query.categoryColumn} = c.id
      WHERE e.${query.categoryColumn} = ?
      ORDER BY ${query.orderBy}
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
    const {
      nama_alat,
      deskripsi,
      harga_sewa,
      stok,
      kategori_id,
      category_id,
    } = req.body;
    const price = Number(harga_sewa);
    const stock = Number(stok);
    const categoryId = Number(kategori_id ?? category_id);
    if (
      typeof nama_alat !== 'string' ||
      !nama_alat.trim() ||
      typeof deskripsi !== 'string' ||
      !deskripsi.trim() ||
      !Number.isFinite(price) ||
      price <= 0 ||
      !Number.isInteger(stock) ||
      stock < 0 ||
      !Number.isInteger(categoryId) ||
      categoryId <= 0
    ) {
      return errorResponse(res, 'Data alat tidak valid', null, 400);
    }

    const query = await getEquipmentQuery();
    const gambar = req.file
      ? `/uploads/equipment/${req.file.filename}`
      : (req.body.gambar || '');

    const [result] = await pool.query<ResultSetHeader>(
      `INSERT INTO equipment (nama_alat, deskripsi, harga_sewa, stok, gambar, ${query.categoryColumn})
       VALUES (?, ?, ?, ?, ?, ?)`,
      [nama_alat.trim(), deskripsi.trim(), price, stock, gambar, categoryId]
    );

    const [newEquipment] = await pool.query<RowDataPacket[]>(
      `SELECT ${query.select} FROM equipment e
       LEFT JOIN categories c ON e.${query.categoryColumn} = c.id
       WHERE e.id = ?`,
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
    const {
      nama_alat,
      deskripsi,
      harga_sewa,
      stok,
      kategori_id,
      category_id,
    } = req.body;
    const price = Number(harga_sewa);
    const stock = Number(stok);
    const categoryId = Number(kategori_id ?? category_id);
    if (
      typeof nama_alat !== 'string' ||
      !nama_alat.trim() ||
      typeof deskripsi !== 'string' ||
      !deskripsi.trim() ||
      !Number.isFinite(price) ||
      price <= 0 ||
      !Number.isInteger(stock) ||
      stock < 0 ||
      !Number.isInteger(categoryId) ||
      categoryId <= 0
    ) {
      return errorResponse(res, 'Data alat tidak valid', null, 400);
    }

    const query = await getEquipmentQuery();
    const updates: Array<{ column: string; value: string | number }> = [
      { column: 'nama_alat', value: nama_alat.trim() },
      { column: 'deskripsi', value: deskripsi.trim() },
      { column: 'harga_sewa', value: price },
      { column: 'stok', value: stock },
      { column: query.categoryColumn, value: categoryId },
    ];
    if (req.file) {
      updates.push({
        column: 'gambar',
        value: `/uploads/equipment/${req.file.filename}`,
      });
    } else if (typeof req.body.gambar === 'string') {
      updates.push({ column: 'gambar', value: req.body.gambar });
    }

    const [result] = await pool.query<ResultSetHeader>(
      `UPDATE equipment SET ${updates.map(({ column }) => `${column} = ?`).join(', ')} WHERE id = ?`,
      [...updates.map(({ value }) => value), id]
    );

    const [updatedEquipment] = await pool.query<RowDataPacket[]>(
      `SELECT ${query.select} FROM equipment e
       LEFT JOIN categories c ON e.${query.categoryColumn} = c.id
       WHERE e.id = ?`,
      [id]
    );

    if (result.affectedRows === 0 && updatedEquipment.length === 0) {
      return errorResponse(res, 'Alat tidak ditemukan', null, 404);
    }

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
    const [rentalDetails] = await pool.query<RowDataPacket[]>(
      'SELECT COUNT(*) AS total FROM rental_details WHERE equipment_id = ?',
      [id]
    );
    if (Number(rentalDetails[0]?.total ?? 0) > 0) {
      return errorResponse(
        res,
        'Alat memiliki riwayat rental dan tidak dapat dihapus',
        null,
        409
      );
    }

    const [result] = await pool.query<ResultSetHeader>(
      'DELETE FROM equipment WHERE id = ?',
      [id]
    );
    if (result.affectedRows === 0) {
      return errorResponse(res, 'Alat tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Alat berhasil dihapus', null);
  } catch (error) {
    console.error('Delete equipment error:', error);
    return errorResponse(res, 'Gagal menghapus alat', null, 500);
  }
};
