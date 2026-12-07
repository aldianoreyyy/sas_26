import { Router } from 'express';
import {
  createPayment,
  getPaymentByRentalId,
  getAllPayments,
  verifyPayment,
  getPaymentProof,
} from '../controllers/paymentController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';
import { uploadImage } from '../middleware/uploadMiddleware';

const router = Router();

// Customer routes
router.post('/', authenticate, uploadImage.single('bukti_pembayaran'), createPayment);
router.get('/rental/:rentalId', authenticate, getPaymentByRentalId);
router.get('/:id/proof', authenticate, getPaymentProof);

// Admin routes
router.get('/', authenticate, authorizeAdmin, getAllPayments);
router.patch('/:id/verify', authenticate, authorizeAdmin, verifyPayment);
router.put('/:id/verify', authenticate, authorizeAdmin, verifyPayment);

export default router;