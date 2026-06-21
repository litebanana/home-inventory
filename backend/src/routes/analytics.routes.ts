import { Router } from 'express';
import { getDashboardAnalytics, getSpendingAnalytics } from '../controllers/analytics.controller';
import { authenticateToken } from '../middleware/auth.middleware';

const router = Router();
router.use(authenticateToken);

router.get('/dashboard', getDashboardAnalytics);
router.get('/spending', getSpendingAnalytics);

export default router;
