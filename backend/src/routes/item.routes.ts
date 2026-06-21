import { Router } from 'express';
import {
  getItems, getItem, createItem, updateItem, deleteItem, markItemStatus,
} from '../controllers/item.controller';
import { authenticateToken } from '../middleware/auth.middleware';

const router = Router();
router.use(authenticateToken);

router.get('/', getItems);
router.get('/:id', getItem);
router.post('/', createItem);
router.put('/:id', updateItem);
router.delete('/:id', deleteItem);
router.patch('/:id/status', markItemStatus);

export default router;
