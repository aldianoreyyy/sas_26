import { Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { AuthRequest, UserPayload } from '../types';
import { errorResponse } from '../utils/responseHandler';

export const authenticate = (req: AuthRequest, res: Response, next: NextFunction) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return errorResponse(res, 'Token tidak ditemukan', null, 401);
    }

    const token = authHeader.substring(7); // Remove 'Bearer '
    const jwtSecret = process.env.JWT_SECRET || 'secret';

    const decoded = jwt.verify(token, jwtSecret) as UserPayload;
    req.user = decoded;

    next();
  } catch (error) {
    return errorResponse(res, 'Token tidak valid', null, 401);
  }
};

export const authorize = (...roles: string[]) => {
  return (req: AuthRequest, res: Response, next: NextFunction) => {
    if (!req.user) {
      return errorResponse(res, 'User tidak terautentikasi', null, 401);
    }

    if (!roles.includes(req.user.role)) {
      return errorResponse(res, 'Akses ditolak', null, 403);
    }

    next();
  };
};

// Shorthand untuk authorize admin
export const authorizeAdmin = authorize('admin');
