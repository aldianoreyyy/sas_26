"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.loginSchema = exports.registerSchema = void 0;
const zod_1 = require("zod");
exports.registerSchema = zod_1.z.object({
    nama: zod_1.z.string().min(3, 'Nama minimal 3 karakter'),
    email: zod_1.z.string().email('Email tidak valid'),
    password: zod_1.z.string().min(6, 'Password minimal 6 karakter'),
    no_hp: zod_1.z.string().min(10, 'Nomor HP minimal 10 digit'),
    alamat: zod_1.z.string().optional(),
});
exports.loginSchema = zod_1.z.object({
    email: zod_1.z.string().email('Email tidak valid'),
    password: zod_1.z.string().min(1, 'Password tidak boleh kosong'),
});
//# sourceMappingURL=authSchemas.js.map