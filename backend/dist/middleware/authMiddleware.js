"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.authorize = exports.authenticate = void 0;
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const responseHandler_1 = require("../utils/responseHandler");
const authenticate = (req, res, next) => {
    try {
        const authHeader = req.headers.authorization;
        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return (0, responseHandler_1.errorResponse)(res, 'Token tidak ditemukan', null, 401);
        }
        const token = authHeader.substring(7); // Remove 'Bearer '
        const jwtSecret = process.env.JWT_SECRET || 'secret';
        const decoded = jsonwebtoken_1.default.verify(token, jwtSecret);
        req.user = decoded;
        next();
    }
    catch (error) {
        return (0, responseHandler_1.errorResponse)(res, 'Token tidak valid', null, 401);
    }
};
exports.authenticate = authenticate;
const authorize = (...roles) => {
    return (req, res, next) => {
        if (!req.user) {
            return (0, responseHandler_1.errorResponse)(res, 'User tidak terautentikasi', null, 401);
        }
        if (!roles.includes(req.user.role)) {
            return (0, responseHandler_1.errorResponse)(res, 'Akses ditolak', null, 403);
        }
        next();
    };
};
exports.authorize = authorize;
//# sourceMappingURL=authMiddleware.js.map