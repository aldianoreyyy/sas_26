import { Request, Response } from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import pool from '../config/database';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { registerSchema, loginSchema } from '../schemas/authSchemas';
import { AuthRequest } from '../types';
import { RowDataPacket } from 'mysql2';
import { getTableColumns } from '../utils/databaseSchema';

const getUserProfileSelect = (columns: Set<string>) => {
  const fields = ['id', 'nama', 'email', 'role'];
  const phoneColumn = columns.has('no_hp')
    ? 'no_hp'
    : columns.has('no_telepon')
      ? 'no_telepon'
      : null;

  if (phoneColumn) {
    fields.push(`${phoneColumn} AS no_hp`);
  }
  if (columns.has('alamat')) {
    fields.push('alamat');
  }
  if (columns.has('created_at')) {
    fields.push('created_at');
  }

  return fields.join(', ');
};

// Register
export const register = async (req: Request, res: Response) => {
  try {
    // Validasi input
    const validatedData = registerSchema.parse(req.body);

    // Cek email sudah terdaftar
    const [existingUser] = await pool.query<RowDataPacket[]>(
      'SELECT id FROM users WHERE email = ?',
      [validatedData.email]
    );

    if (existingUser.length > 0) {
      return errorResponse(res, 'Email sudah terdaftar', null, 400);
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(validatedData.password, 10);

    // Older hosted databases may not yet have optional profile columns.
    const availableColumns = await getTableColumns('users');
    const insertFields: Array<{ column: string; value: string | null }> = [
      { column: 'nama', value: validatedData.nama },
      { column: 'email', value: validatedData.email },
      { column: 'password', value: hashedPassword },
    ];

    const phoneColumn = availableColumns.has('no_hp')
      ? 'no_hp'
      : availableColumns.has('no_telepon')
        ? 'no_telepon'
        : null;
    if (phoneColumn) {
      insertFields.push({ column: phoneColumn, value: validatedData.no_hp });
    }
    if (availableColumns.has('alamat')) {
      insertFields.push({
        column: 'alamat',
        value: validatedData.alamat || null,
      });
    }

    await pool.query(
      `INSERT INTO users (${insertFields.map(({ column }) => column).join(', ')})
       VALUES (${insertFields.map(() => '?').join(', ')})`,
      insertFields.map(({ value }) => value)
    );

    return successResponse(
      res,
      'Registrasi berhasil',
      { message: 'Silakan login dengan akun Anda' },
      201
    );
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse(res, 'Validasi gagal', error.errors, 400);
    }
    console.error('Register error:', error);
    return errorResponse(res, 'Terjadi kesalahan saat registrasi', null, 500);
  }
};

// Login
export const login = async (req: Request, res: Response) => {
  try {
    // Validasi input
    const validatedData = loginSchema.parse(req.body);

    // Cari user berdasarkan email
    const [users] = await pool.query<RowDataPacket[]>(
      'SELECT * FROM users WHERE email = ?',
      [validatedData.email]
    );

    if (users.length === 0) {
      return errorResponse(res, 'Email atau password salah', null, 401);
    }

    const user = users[0];

    // Verifikasi password
    const isPasswordValid = await bcrypt.compare(validatedData.password, user.password);

    if (!isPasswordValid) {
      return errorResponse(res, 'Email atau password salah', null, 401);
    }

    // Generate JWT token
    const jwtSecret = process.env.JWT_SECRET || 'secret';

    const token = jwt.sign(
      {
        id: user.id,
        email: user.email,
        role: user.role,
      },
      jwtSecret,
      { expiresIn: '7d' }
    );

    // Response (tanpa password)
    const { password, ...userWithoutPassword } = user;
    if (!userWithoutPassword.no_hp && userWithoutPassword.no_telepon) {
      userWithoutPassword.no_hp = userWithoutPassword.no_telepon;
    }

    return successResponse(res, 'Login berhasil', {
      token,
      user: userWithoutPassword,
    });
  } catch (error: any) {
    if (error.name === 'ZodError') {
      return errorResponse(res, 'Validasi gagal', error.errors, 400);
    }
    console.error('Login error:', error);
    return errorResponse(res, 'Terjadi kesalahan saat login', null, 500);
  }
};

// Get Current User
export const me = async (req: AuthRequest, res: Response) => {
  try {
    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    // Get user data from database
    const userColumns = await getTableColumns('users');
    const [users] = await pool.query<RowDataPacket[]>(
      `SELECT ${getUserProfileSelect(userColumns)} FROM users WHERE id = ?`,
      [req.user.id]
    );

    if (users.length === 0) {
      return errorResponse(res, 'User tidak ditemukan', null, 404);
    }

    return successResponse(res, 'Data user berhasil diambil', users[0]);
  } catch (error) {
    console.error('Get me error:', error);
    return errorResponse(res, 'Terjadi kesalahan saat mengambil data user', null, 500);
  }
};

// Update Profile
export const updateProfile = async (req: AuthRequest, res: Response) => {
  try {
    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    const { nama, no_hp, alamat } = req.body;

    // Validasi input
    if (!nama || !no_hp) {
      return errorResponse(res, 'Nama dan nomor telepon wajib diisi', null, 400);
    }

    const userColumns = await getTableColumns('users');
    const updates: Array<{ column: string; value: string | null }> = [
      { column: 'nama', value: nama },
    ];
    const phoneColumn = userColumns.has('no_hp')
      ? 'no_hp'
      : userColumns.has('no_telepon')
        ? 'no_telepon'
        : null;
    if (phoneColumn) {
      updates.push({ column: phoneColumn, value: no_hp });
    }
    if (userColumns.has('alamat')) {
      updates.push({ column: 'alamat', value: alamat || null });
    }

    await pool.query(
      `UPDATE users SET ${updates.map(({ column }) => `${column} = ?`).join(', ')} WHERE id = ?`,
      [...updates.map(({ value }) => value), req.user.id]
    );

    // Get updated user data
    const [users] = await pool.query<RowDataPacket[]>(
      `SELECT ${getUserProfileSelect(userColumns)} FROM users WHERE id = ?`,
      [req.user.id]
    );

    return successResponse(res, 'Profile berhasil diupdate', users[0]);
  } catch (error) {
    console.error('Update profile error:', error);
    return errorResponse(res, 'Gagal mengupdate profile', null, 500);
  }
};

// Change Password
export const changePassword = async (req: AuthRequest, res: Response) => {
  try {
    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    const { current_password, new_password, confirm_password } = req.body;

    // Validasi input
    if (!current_password || !new_password || !confirm_password) {
      return errorResponse(res, 'Semua field wajib diisi', null, 400);
    }

    if (new_password !== confirm_password) {
      return errorResponse(res, 'Password baru tidak sama', null, 400);
    }

    if (new_password.length < 6) {
      return errorResponse(res, 'Password baru minimal 6 karakter', null, 400);
    }

    // Get current user data
    const [users] = await pool.query<RowDataPacket[]>(
      'SELECT password FROM users WHERE id = ?',
      [req.user.id]
    );

    if (users.length === 0) {
      return errorResponse(res, 'User tidak ditemukan', null, 404);
    }

    // Verify current password
    const isPasswordValid = await bcrypt.compare(current_password, users[0].password);

    if (!isPasswordValid) {
      return errorResponse(res, 'Password lama tidak sesuai', null, 401);
    }

    // Hash new password
    const hashedPassword = await bcrypt.hash(new_password, 10);

    // Update password
    await pool.query(
      'UPDATE users SET password = ? WHERE id = ?',
      [hashedPassword, req.user.id]
    );

    return successResponse(res, 'Password berhasil diubah', null);
  } catch (error) {
    console.error('Change password error:', error);
    return errorResponse(res, 'Gagal mengubah password', null, 500);
  }
};
