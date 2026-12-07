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
import { uploadImage } from '../middleware/uploadMiddleware';

const router = Router();

// Public routes (can view equipment)
router.get('/', getAllEquipment);
router.get('/search', searchEquipment);
router.get('/category/:categoryId', getEquipmentByCategory);
router.get('/:id', getEquipmentById);

// Admin only routes
router.post('/', authenticate, authorizeAdmin, uploadImage.single('gambar'), createEquipment);
router.put('/:id', authenticate, authorizeAdmin, uploadImage.single('gambar'), updateEquipment);
router.delete('/:id', authenticate, authorizeAdmin, deleteEquipment);

export default router;
