import { Router, Response } from 'express';
import { authenticateToken, AuthRequest } from '../middleware/auth.middleware';
import { Maintenance } from '../models/maintenance.model';

const router = Router();
router.use(authenticateToken);

router.get('/', async (req: AuthRequest, res: Response) => {
  const tasks = await Maintenance.find({ user: req.user!.id })
    .populate('item', 'name brand category')
    .sort({ nextDueDate: 1 });
  res.json({ success: true, data: tasks });
});

router.post('/', async (req: AuthRequest, res: Response) => {
  const task = await Maintenance.create({ ...req.body, user: req.user!.id });
  res.status(201).json({ success: true, data: task });
});

router.put('/:id', async (req: AuthRequest, res: Response) => {
  const task = await Maintenance.findOneAndUpdate(
    { _id: req.params.id, user: req.user!.id },
    req.body,
    { new: true }
  );
  if (!task) { res.status(404).json({ message: 'Task not found' }); return; }
  res.json({ success: true, data: task });
});

// Mark as done + log a record
router.post('/:id/complete', async (req: AuthRequest, res: Response) => {
  const { serviceProvider, cost, notes } = req.body;
  const task = await Maintenance.findOne({ _id: req.params.id, user: req.user!.id });
  if (!task) { res.status(404).json({ message: 'Task not found' }); return; }

  task.records.push({ date: new Date(), serviceProvider, cost, notes });

  // Reschedule based on recurrence
  if (task.recurrence !== 'one_time') {
    const next = new Date(task.nextDueDate);
    if (task.recurrence === 'monthly') next.setMonth(next.getMonth() + 1);
    else if (task.recurrence === 'quarterly') next.setMonth(next.getMonth() + 3);
    else if (task.recurrence === 'yearly') next.setFullYear(next.getFullYear() + 1);
    else if (task.recurrence === 'custom' && task.customDays)
      next.setDate(next.getDate() + task.customDays);
    task.nextDueDate = next;
  } else {
    task.isCompleted = true;
  }

  await task.save();
  res.json({ success: true, data: task });
});

router.delete('/:id', async (req: AuthRequest, res: Response) => {
  await Maintenance.findOneAndDelete({ _id: req.params.id, user: req.user!.id });
  res.json({ success: true, message: 'Task deleted' });
});

export default router;
