import { randomUUID } from 'crypto';
import fs from 'fs';
import multer from 'multer';
import path from 'path';

const storage = multer.diskStorage({
  destination: (req, file, callback) => {
    const subdirectory =
      file.fieldname === 'bukti_pembayaran' ? 'payments' : 'equipment';
    const directory = path.resolve(__dirname, '../../uploads', subdirectory);
    fs.mkdir(directory, { recursive: true }, (error) => {
      callback(error, directory);
    });
  },
  filename: (req, file, callback) => {
    callback(null, `${randomUUID()}${path.extname(file.originalname).toLowerCase()}`);
  },
});

export const uploadImage = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 },
  fileFilter: (req, file, callback) => {
    const allowedTypes = ['image/jpeg', 'image/png', 'image/webp'];
    const allowedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];
    const extension = path.extname(file.originalname).toLowerCase();
    if (
      !allowedExtensions.includes(extension) ||
      (!allowedTypes.includes(file.mimetype) &&
        file.mimetype !== 'application/octet-stream')
    ) {
      callback(new Error('Format gambar harus JPEG, PNG, atau WebP'));
      return;
    }

    callback(null, true);
  },
});
