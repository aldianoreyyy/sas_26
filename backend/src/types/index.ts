import { Request } from 'express';

// User Types
export interface User {
  id: number;
  nama: string;
  email: string;
  password: string;
  no_hp: string;
  alamat?: string;
  role: 'admin' | 'customer' | 'user';
  created_at: Date;
  updated_at: Date;
}

export interface UserPayload {
  id: number;
  email: string;
  role: 'admin' | 'customer' | 'user';
}

// Custom Request dengan user
export interface AuthRequest extends Request {
  user?: UserPayload;
}

// Login & Register Request
export interface LoginRequest {
  email: string;
  password: string;
}

export interface RegisterRequest {
  nama: string;
  email: string;
  password: string;
  no_hp: string;
  alamat?: string;
}
