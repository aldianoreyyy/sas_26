import { Router } from 'express';
import {
  getAllEquipment,
  getEquipmentById,
  searchEquipment,
  getEquipmentByCategory,
  createEquipment,
  updateEquipment,
  deleteEquipment,
} from '../controllers/equipmentController';
import { authenticate, authorizeAdmin } from '../middleware/authMiddleware';

const router = Router();

// Public routes (can view equipment)
router.get('/', getAllEquipment);
router.get('/search', searchEquipment);
router.get('/category/:categoryId', getEquipmentByCategory);
router.get('/:id', getEquipmentById);

// Admin only routes
router.post('/', authenticate, authorizeAdmin, createEquipment);
router.put('/:id', authenticate, authorizeAdmin, updateEquipment);
router.delete('/:id', authenticate, authorizeAdmin, deleteEquipment);

export default router;
