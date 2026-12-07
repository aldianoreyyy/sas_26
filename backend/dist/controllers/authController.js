"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.me = exports.login = exports.register = void 0;
const bcrypt_1 = __importDefault(require("bcrypt"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const database_1 = __importDefault(require("../config/database"));
const responseHandler_1 = require("../utils/responseHandler");
const authSchemas_1 = require("../schemas/authSchemas");
// Register
const register = async (req, res) => {
    try {
        // Validasi input
        const validatedData = authSchemas_1.registerSchema.parse(req.body);
        // Cek email sudah terdaftar
        const [existingUser] = await database_1.default.query('SELECT id FROM users WHERE email = ?', [validatedData.email]);
        if (existingUser.length > 0) {
            return (0, responseHandler_1.errorResponse)(res, 'Email sudah terdaftar', null, 400);
        }
        // Hash password
        const hashedPassword = await bcrypt_1.default.hash(validatedData.password, 10);
        // Insert user (role otomatis customer)
        const [result] = await database_1.default.query(`INSERT INTO users (nama, email, password, no_hp, alamat, role) 
       VALUES (?, ?, ?, ?, ?, 'customer')`, [
            validatedData.nama,
            validatedData.email,
            hashedPassword,
            validatedData.no_hp,
            validatedData.alamat || null,
        ]);
        return (0, responseHandler_1.successResponse)(res, 'Registrasi berhasil', { message: 'Silakan login dengan akun Anda' }, 201);
    }
    catch (error) {
        if (error.name === 'ZodError') {
            return (0, responseHandler_1.errorResponse)(res, 'Validasi gagal', error.errors, 400);
        }
        console.error('Register error:', error);
        return (0, responseHandler_1.errorResponse)(res, 'Terjadi kesalahan saat registrasi', null, 500);
    }
};
exports.register = register;
// Login
const login = async (req, res) => {
    try {
        // Validasi input
        const validatedData = authSchemas_1.loginSchema.parse(req.body);
        // Cari user berdasarkan email
        const [users] = await database_1.default.query('SELECT * FROM users WHERE email = ?', [validatedData.email]);
        if (users.length === 0) {
            return (0, responseHandler_1.errorResponse)(res, 'Email atau password salah', null, 401);
        }
        const user = users[0];
        // Verifikasi password
        const isPasswordValid = await bcrypt_1.default.compare(validatedData.password, user.password);
        if (!isPasswordValid) {
            return (0, responseHandler_1.errorResponse)(res, 'Email atau password salah', null, 401);
        }
        // Generate JWT token
        const jwtSecret = process.env.JWT_SECRET || 'secret';
        const token = jsonwebtoken_1.default.sign({
            id: user.id,
            email: user.email,
            role: user.role,
        }, jwtSecret, { expiresIn: '7d' });
        // Response (tanpa password)
        const { password, ...userWithoutPassword } = user;
        return (0, responseHandler_1.successResponse)(res, 'Login berhasil', {
            token,
            user: userWithoutPassword,
        });
    }
    catch (error) {
        if (error.name === 'ZodError') {
            return (0, responseHandler_1.errorResponse)(res, 'Validasi gagal', error.errors, 400);
        }
        console.error('Login error:', error);
        return (0, responseHandler_1.errorResponse)(res, 'Terjadi kesalahan saat login', null, 500);
    }
};
exports.login = login;
// Get Current User
const me = async (req, res) => {
    try {
        if (!req.user) {
            return (0, responseHandler_1.errorResponse)(res, 'User tidak terautentikasi', null, 401);
        }
        // Get user data from database
        const [users] = await database_1.default.query('SELECT id, nama, email, no_hp, alamat, role, created_at FROM users WHERE id = ?', [req.user.id]);
        if (users.length === 0) {
            return (0, responseHandler_1.errorResponse)(res, 'User tidak ditemukan', null, 404);
        }
        return (0, responseHandler_1.successResponse)(res, 'Data user berhasil diambil', users[0]);
    }
    catch (error) {
        console.error('Get me error:', error);
        return (0, responseHandler_1.errorResponse)(res, 'Terjadi kesalahan saat mengambil data user', null, 500);
    }
};
exports.me = me;
//# sourceMappingURL=authController.js.map