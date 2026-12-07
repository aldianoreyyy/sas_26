import { Request, Response } from 'express';
import { ResultSetHeader, RowDataPacket } from 'mysql2';
import { PoolConnection } from 'mysql2/promise';
import pool from '../config/database';
import { AuthRequest } from '../types';
import { getTableColumns } from '../utils/databaseSchema';
import { errorResponse, successResponse } from '../utils/responseHandler';

const getReturnSelect = (columns: Set<string>) => {
  const fields = ['ret.*'];
  if (!columns.has('denda')) fields.push('0 AS denda');
  if (!columns.has('status')) fields.push("'diterima' AS status");
  if (!columns.has('created_at')) fields.push('NULL AS created_at');
  if (!columns.has('updated_at')) fields.push('NULL AS updated_at');
  return fields.join(', ');
};

export const getAllReturns = async (_req: Request, res: Response) => {
  try {
    const columns = await getTableColumns('returns');
    const orderBy = columns.has('tanggal_pengembalian')
      ? 'ret.tanggal_pengembalian'
      : 'ret.id';
    const [returns] = await pool.query<RowDataPacket[]>(`
      SELECT ${getReturnSelect(columns)}, r.user_id, u.nama AS user_name
      FROM returns ret
      JOIN rentals r ON r.id = ret.rental_id
      JOIN users u ON u.id = r.user_id
      ORDER BY ${orderBy} DESC
    `);
    return successResponse(res, 'Data pengembalian berhasil diambil', returns);
  } catch (error) {
    console.error('Get returns error:', error);
    return errorResponse(res, 'Gagal mengambil data pengembalian', null, 500);
  }
};

export const getReturnByRentalId = async (req: Request, res: Response) => {
  try {
    const columns = await getTableColumns('returns');
    const [returns] = await pool.query<RowDataPacket[]>(
      `SELECT ${getReturnSelect(columns)} FROM returns ret WHERE ret.rental_id = ?`,
      [req.params.rentalId]
    );
    if (returns.length === 0) {
      return errorResponse(res, 'Data pengembalian tidak ditemukan', null, 404);
    }
    return successResponse(
      res,
      'Data pengembalian berhasil diambil',
      returns[0]
    );
  } catch (error) {
    console.error('Get return by rental error:', error);
    return errorResponse(res, 'Gagal mengambil data pengembalian', null, 500);
  }
};

export const createReturn = async (req: AuthRequest, res: Response) => {
  let connection: PoolConnection | undefined;
  let transactionStarted = false;
  try {
    const rentalId = Number(req.body.rental_id);
    const kondisiAlat =
      typeof req.body.kondisi_alat === 'string'
        ? req.body.kondisi_alat.trim()
        : '';
    const catatan =
      typeof req.body.catatan === 'string' ? req.body.catatan.trim() : '';
    const denda = Number(req.body.denda ?? 0);

    if (
      !Number.isInteger(rentalId) ||
      rentalId <= 0 ||
      !kondisiAlat ||
      !Number.isFinite(denda) ||
      denda < 0
    ) {
      return errorResponse(res, 'Data pengembalian tidak valid', null, 400);
    }
    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    connection = await pool.getConnection();
    await connection.beginTransaction();
    transactionStarted = true;

    const [rentals] = await connection.query<RowDataPacket[]>(
      'SELECT id, status_pesanan FROM rentals WHERE id = ? FOR UPDATE',
      [rentalId]
    );
    if (rentals.length === 0) {
      await connection.rollback();
      transactionStarted = false;
      return errorResponse(res, 'Pesanan tidak ditemukan', null, 404);
    }
    if (
      !['sedang_disewa', 'menunggu_pengembalian'].includes(
        rentals[0].status_pesanan
      )
    ) {
      await connection.rollback();
      transactionStarted = false;
      return errorResponse(
        res,
        'Pesanan belum berada pada tahap pengembalian',
        null,
        409
      );
    }

    const [existingReturns] = await connection.query<RowDataPacket[]>(
      'SELECT id FROM returns WHERE rental_id = ? LIMIT 1',
      [rentalId]
    );
    if (existingReturns.length > 0) {
      await connection.rollback();
      transactionStarted = false;
      return errorResponse(
        res,
        'Pengembalian untuk pesanan ini sudah dicatat',
        null,
        409
      );
    }

    const [details] = await connection.query<RowDataPacket[]>(
      'SELECT equipment_id, jumlah FROM rental_details WHERE rental_id = ?',
      [rentalId]
    );
    if (details.length === 0) {
      await connection.rollback();
      transactionStarted = false;
      return errorResponse(
        res,
        'Rincian alat pada pesanan tidak ditemukan',
        null,
        409
      );
    }

    const columns = await getTableColumns('returns');
    const insertFields: Array<{ column: string; value: string | number }> = [
      { column: 'rental_id', value: rentalId },
      { column: 'kondisi_alat', value: kondisiAlat },
    ];
    if (columns.has('catatan')) {
      insertFields.push({ column: 'catatan', value: catatan });
    }
    if (columns.has('denda')) {
      insertFields.push({ column: 'denda', value: denda });
    }
    if (columns.has('status')) {
      insertFields.push({ column: 'status', value: 'diterima' });
    }
    if (columns.has('verified_by')) {
      insertFields.push({ column: 'verified_by', value: req.user.id });
    }

    const [result] = await connection.query<ResultSetHeader>(
      `INSERT INTO returns (${insertFields
        .map(({ column }) => column)
        .join(', ')})
       VALUES (${insertFields.map(() => '?').join(', ')})`,
      insertFields.map(({ value }) => value)
    );

    for (const detail of details) {
      await connection.query(
        'UPDATE equipment SET stok = stok + ? WHERE id = ?',
        [detail.jumlah, detail.equipment_id]
      );
    }
    await connection.query(
      "UPDATE rentals SET status_pesanan = 'selesai' WHERE id = ?",
      [rentalId]
    );

    await connection.commit();
    transactionStarted = false;

    const [createdReturns] = await pool.query<RowDataPacket[]>(
      `SELECT ${getReturnSelect(columns)} FROM returns ret WHERE ret.id = ?`,
      [result.insertId]
    );
    return successResponse(
      res,
      'Pengembalian berhasil dicatat',
      createdReturns[0],
      201
    );
  } catch (error) {
    if (connection && transactionStarted) {
      await connection.rollback();
    }
    console.error('Create return error:', error);
    return errorResponse(res, 'Gagal mencatat pengembalian', null, 500);
  } finally {
    connection?.release();
  }
};
