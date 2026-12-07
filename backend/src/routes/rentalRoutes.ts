import { Router } from 'express';
import {
  getUserRentals,
  getRentalDetails,
  getRentalById,
  createRental,
  getAllRentals,
  updateRentalStatus,
} from '../controllers/rentalController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';

const router = Router();

// Customer routes
router.get('/user', authenticate, getUserRentals);
router.get('/details', authenticate, getRentalDetails);
router.get('/:id', authenticate, getRentalById);
router.post('/', authenticate, createRental);
router.put('/:id/status', authenticate, updateRentalStatus);

// Admin routes
router.get('/', authenticate, authorizeAdmin, getAllRentals);
router.patch('/:id/status', authenticate, authorizeAdmin, updateRentalStatus);

export default router;
