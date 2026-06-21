import { Router } from 'express';
import { authenticateToken } from '../middleware/auth.middleware';
import { upload } from '../config/cloudinary';
import {
  scanReceipt,
  categorizeItem,
  warrantyAssistant,
  estimateValue,
} from '../controllers/ai.controller';

const router = Router();
router.use(authenticateToken);

router.post('/scan-receipt', upload.single('receipt'), scanReceipt);
router.post('/categorize', categorizeItem);
router.post('/warranty-assistant', warrantyAssistant);
router.post('/estimate-value', estimateValue);

export default router;
