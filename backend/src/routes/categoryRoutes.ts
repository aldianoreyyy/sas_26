import { Router } from 'express';
import {
  getAllCategories,
  getCategoryById,
  createCategory,
  updateCategory,
  deleteCategory,
} from '../controllers/categoryController';
import { getKatalog } from '../controllers/equipmentController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';

const router = Router();

// Public routes
router.get('/', getAllCategories);
router.get('/katalog', getKatalog);
router.get('/:id', getCategoryById);

// Admin only routes
router.post('/', authenticate, authorizeAdmin, createCategory);
router.put('/:id', authenticate, authorizeAdmin, updateCategory);
router.delete('/:id', authenticate, authorizeAdmin, deleteCategory);

export default router;
