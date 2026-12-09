import { Router } from 'express';
import {
  createPayment,
  getPaymentByRentalId,
  getAllPayments,
  verifyPayment,
} from '../controllers/paymentController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';

const router = Router();

// Customer routes
router.post('/', authenticate, createPayment);
router.get('/rental/:rentalId', authenticate, getPaymentByRentalId);

// Admin routes
router.get('/', authenticate, authorizeAdmin, getAllPayments);
router.patch('/:id/verify', authenticate, authorizeAdmin, verifyPayment);
router.put('/:id/verify', authenticate, authorizeAdmin, verifyPayment);

export default router;
