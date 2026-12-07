import { Router } from 'express';
import {
  createReturn,
  getAllReturns,
  getReturnByRentalId,
} from '../controllers/returnController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';

const router = Router();

router.get('/', authenticate, authorizeAdmin, getAllReturns);
router.get(
  '/rental/:rentalId',
  authenticate,
  authorizeAdmin,
  getReturnByRentalId
);
router.post('/', authenticate, authorizeAdmin, createReturn);

export default router;
