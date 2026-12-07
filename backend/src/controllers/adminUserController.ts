import { Request, Response } from 'express';
import { RowDataPacket } from 'mysql2';
import pool from '../config/database';
import { getTableColumns } from '../utils/databaseSchema';
import { errorResponse, successResponse } from '../utils/responseHandler';

const fieldsForUser = (columns: Set<string>) => {
  const fields = ['id', 'nama', 'email', 'role'];
  const phoneColumn = columns.has('no_hp')
    ? 'no_hp'
    : columns.has('no_telepon')
      ? 'no_telepon'
      : null;
  if (phoneColumn) fields.push(`${phoneColumn} AS no_hp`);
  if (columns.has('alamat')) fields.push('alamat');
  if (columns.has('created_at')) fields.push('created_at');
  return fields.join(', ');
};
export const getAdminUsers = async (_req: Request, res: Response) => {
  try {
    const columns = await getTableColumns('users');
    const orderBy = columns.has('created_at')
      ? 'created_at DESC'
      : 'id DESC';
    const [users] = await pool.query<RowDataPacket[]>(
      `SELECT ${fieldsForUser(columns)} FROM users
       WHERE role <> 'admin'
       ORDER BY ${orderBy}`
    );

    return successResponse(res, 'Data pelanggan berhasil diambil', users);
  } catch (error) {
    console.error('Get admin users error:', error);
    return errorResponse(res, 'Gagal mengambil data pelanggan', null, 500);
  }
};

export const updateAdminUser = async (req: Request, res: Response) => {
  try {
    const userId = Number(req.params.id);
    const { nama, no_hp, alamat } = req.body;
    if (
      !Number.isInteger(userId) ||
      userId <= 0 ||
      typeof nama !== 'string' ||
      !nama.trim() ||
      typeof no_hp !== 'string' ||
      !no_hp.trim()
    ) {
      return errorResponse(res, 'Data pelanggan tidak valid', null, 400);
    }

    const columns = await getTableColumns('users');
    const assignments = ['nama = ?'];
    const values: Array<string | number | null> = [nama.trim()];
    const phoneColumn = columns.has('no_hp')
      ? 'no_hp'
      : columns.has('no_telepon')
        ? 'no_telepon'
        : null;
    if (phoneColumn) {
      assignments.push(`${phoneColumn} = ?`);
      values.push(no_hp.trim());
    }
    if (columns.has('alamat')) {
      assignments.push('alamat = ?');
      values.push(typeof alamat === 'string' && alamat.trim() ? alamat.trim() : null);
    }
    values.push(userId);

    await pool.query(
      `UPDATE users SET ${assignments.join(', ')}
       WHERE id = ? AND role <> 'admin'`,
      values
    );
    const [users] = await pool.query<RowDataPacket[]>(
      `SELECT ${fieldsForUser(columns)} FROM users
       WHERE id = ? AND role <> 'admin'`,
      [userId]
    );
    if (users.length === 0) {
      return errorResponse(res, 'Pelanggan tidak ditemukan', null, 404);
    }
    return successResponse(res, 'Data pelanggan berhasil diperbarui', users[0]);
  } catch (error) {
    console.error('Update admin user error:', error);
    return errorResponse(res, 'Gagal memperbarui data pelanggan', null, 500);
  }
};

export const deleteAdminUser = async (req: Request, res: Response) => {
  try {
    const userId = Number(req.params.id);
    if (!Number.isInteger(userId) || userId <= 0) {
      return errorResponse(res, 'ID pelanggan tidak valid', null, 400);
    }

    const [users] = await pool.query<RowDataPacket[]>(
      "SELECT id FROM users WHERE id = ? AND role <> 'admin'",
      [userId]
    );
    if (users.length === 0) {
      return errorResponse(res, 'Pelanggan tidak ditemukan', null, 404);
    }

    const [rentals] = await pool.query<RowDataPacket[]>(
      'SELECT COUNT(*) AS total FROM rentals WHERE user_id = ?',
      [userId]
    );
    if (Number(rentals[0]?.total ?? 0) > 0) {
      return errorResponse(
        res,
        'Pelanggan memiliki riwayat rental dan tidak dapat dihapus',
        null,
        409
      );
    }

    await pool.query(
      "DELETE FROM users WHERE id = ? AND role <> 'admin'",
      [userId]
    );
    return successResponse(res, 'Pelanggan berhasil dihapus', null);
  } catch (error) {
    console.error('Delete admin user error:', error);
    return errorResponse(res, 'Gagal menghapus pelanggan', null, 500);
  }
};

