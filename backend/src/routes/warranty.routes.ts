import { Router } from 'express';
import { authenticateToken } from '../middleware/auth.middleware';
import { Warranty } from '../models/warranty.model';
import { AuthRequest } from '../middleware/auth.middleware';
import { Response } from 'express';

const router = Router();
router.use(authenticateToken);

router.get('/', async (req: AuthRequest, res: Response) => {
  const now = new Date();
  const warranties = await Warranty.find({ user: req.user!.id })
    .populate('item', 'name brand model category attachments')
    .sort({ expirationDate: 1 });
  res.json({ success: true, data: warranties });
});

router.post('/', async (req: AuthRequest, res: Response) => {
  const warranty = await Warranty.create({ ...req.body, user: req.user!.id });
  res.status(201).json({ success: true, data: warranty });
});

router.put('/:id', async (req: AuthRequest, res: Response) => {
  const warranty = await Warranty.findOneAndUpdate(
    { _id: req.params.id, user: req.user!.id },
    req.body,
    { new: true }
  );
  if (!warranty) { res.status(404).json({ message: 'Warranty not found' }); return; }
  res.json({ success: true, data: warranty });
});

router.delete('/:id', async (req: AuthRequest, res: Response) => {
  await Warranty.findOneAndDelete({ _id: req.params.id, user: req.user!.id });
  res.json({ success: true, message: 'Warranty deleted' });
});

export default router;
