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
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024, // maksimal 5MB
  },
});