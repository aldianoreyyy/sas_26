import { Router } from 'express';
import {
  deleteAdminUser,
  getAdminUsers,
  updateAdminUser,
} from '../controllers/adminUserController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';

const router = Router();

router.get('/', authenticate, authorizeAdmin, getAdminUsers);
router.put('/:id', authenticate, authorizeAdmin, updateAdminUser);
router.delete('/:id', authenticate, authorizeAdmin, deleteAdminUser);

export default router;
