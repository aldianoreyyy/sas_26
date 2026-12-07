import { Request, Response } from 'express';
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { successResponse, errorResponse } from '../utils/responseHandler';
import { registerSchema, loginSchema } from '../schemas/authSchemas';
import { AuthRequest } from '../types';

// In-memory storage (temporary, tanpa database)
interface User {
  id: number;
  nama: string;
  email: string;
  password: string;
  no_hp: string;
  alamat?: string;
  role: string;
  created_at: Date;
}

let users: User[] = [
  // Default admin
  {
    id: 1,
    nama: 'Admin',
    email: 'admin@camp.com',
    password: '$2b$10$8vZ4QJ0bZxK0YVqGxJZxJ.xK8xKxKxKxKxKxKxKxKxKxKxKxKxK', // admin123
    no_hp: '081234567890',
    role: 'admin',
    created_at: new Date(),
  }
];

let userIdCounter = 2;

// Register
export const register = async (req: Request, res: Response) => {
  try {
    console.log('📝 Register request:', req.body);
    
    // Validasi input
    const validatedData = registerSchema.parse(req.body);
    console.log('✅ Validation passed');

    // Cek email sudah terdaftar
    const existingUser = users.find(u => u.email === validatedData.email);
    if (existingUser) {
      console.log('❌ Email already exists');
      return errorResponse(res, 'Email sudah terdaftar', null, 400);
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(validatedData.password, 10);
    console.log('🔐 Password hashed');

    // Create user
    const newUser: User = {
      id: userIdCounter++,
      nama: validatedData.nama,
      email: validatedData.email,
      password: hashedPassword,
      no_hp: validatedData.no_hp,
      alamat: validatedData.alamat,
      role: 'customer',
      created_at: new Date(),
    };

    users.push(newUser);
    console.log('✅ User created:', { id: newUser.id, email: newUser.email });
    console.log('📊 Total users:', users.length);

    return successResponse(
      res,
      'Registrasi berhasil',
      { message: 'Silakan login dengan akun Anda' },
      201
    );
  } catch (error: any) {
    console.error('❌ Register error:', error);
    if (error.name === 'ZodError') {
      return errorResponse(res, 'Validasi gagal', error.errors, 400);
    }
    return errorResponse(res, 'Terjadi kesalahan saat registrasi', error.message, 500);
  }
};

// Login
export const login = async (req: Request, res: Response) => {
  try {
    console.log('🔑 Login request:', { email: req.body.email });
    
    // Validasi input
    const validatedData = loginSchema.parse(req.body);
    console.log('✅ Validation passed');

    // Cari user berdasarkan email
    const user = users.find(u => u.email === validatedData.email);
    if (!user) {
      console.log('❌ User not found');
      return errorResponse(res, 'Email atau password salah', null, 401);
    }

    console.log('👤 User found:', { id: user.id, email: user.email });

    // Verifikasi password
    const isPasswordValid = await bcrypt.compare(validatedData.password, user.password);
    if (!isPasswordValid) {
      console.log('❌ Password invalid');
      return errorResponse(res, 'Email atau password salah', null, 401);
    }

    console.log('✅ Password valid');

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

    console.log('🎫 Token generated');

    // Response (tanpa password)
    const { password, ...userWithoutPassword } = user;

    return successResponse(res, 'Login berhasil', {
      token,
      user: userWithoutPassword,
    });
  } catch (error: any) {
    console.error('❌ Login error:', error);
    if (error.name === 'ZodError') {
      return errorResponse(res, 'Validasi gagal', error.errors, 400);
    }
    return errorResponse(res, 'Terjadi kesalahan saat login', error.message, 500);
  }
};

// Get Current User
export const me = async (req: AuthRequest, res: Response) => {
  try {
    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    console.log('👤 Get user data:', req.user.id);

    // Get user data
    const user = users.find(u => u.id === req.user!.id);
    if (!user) {
      return errorResponse(res, 'User tidak ditemukan', null, 404);
    }

    const { password, ...userWithoutPassword } = user;
    return successResponse(res, 'Data user berhasil diambil', userWithoutPassword);
  } catch (error) {
    console.error('❌ Get me error:', error);
    return errorResponse(res, 'Terjadi kesalahan saat mengambil data user', null, 500);
  }
};

// Debug: Get all users (untuk testing)
export const getAllUsers = (req: Request, res: Response) => {
  const usersWithoutPassword = users.map(({ password, ...user }) => user);
  return successResponse(res, 'Semua user', usersWithoutPassword);
};
