import { Router, Response } from 'express';
import { authenticateToken, AuthRequest } from '../middleware/auth.middleware';
import { Room } from '../models/room.model';
import { Item } from '../models/item.model';

const router = Router();
router.use(authenticateToken);

router.get('/', async (req: AuthRequest, res: Response) => {
  const rooms = await Room.find({ user: req.user!.id }).sort({ floor: 1, name: 1 });
  // Attach item counts
  const roomsWithCounts = await Promise.all(
    rooms.map(async (room) => {
      const count = await Item.countDocuments({ room: room._id, status: 'active' });
      return { ...room.toJSON(), itemCount: count };
    })
  );
  res.json({ success: true, data: roomsWithCounts });
});

router.post('/', async (req: AuthRequest, res: Response) => {
  const room = await Room.create({ ...req.body, user: req.user!.id });
  res.status(201).json({ success: true, data: room });
});

router.put('/:id', async (req: AuthRequest, res: Response) => {
  const room = await Room.findOneAndUpdate(
    { _id: req.params.id, user: req.user!.id },
    req.body,
    { new: true }
  );
  if (!room) { res.status(404).json({ message: 'Room not found' }); return; }
  res.json({ success: true, data: room });
});

router.delete('/:id', async (req: AuthRequest, res: Response) => {
  await Room.findOneAndDelete({ _id: req.params.id, user: req.user!.id });
  // Unassign items in this room
  await Item.updateMany({ room: req.params.id }, { $unset: { room: '' } });
  res.json({ success: true, message: 'Room deleted' });
});

router.get('/:id/items', async (req: AuthRequest, res: Response) => {
  const items = await Item.find({ room: req.params.id, user: req.user!.id, status: 'active' });
  res.json({ success: true, data: items });
});

export default router;
