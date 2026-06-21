import { Response } from 'express';
import { Item } from '../models/item.model';
import { AuthRequest } from '../middleware/auth.middleware';
import { v4 as uuidv4 } from 'uuid';

export const getItems = async (req: AuthRequest, res: Response): Promise<void> => {
  const {
    search, category, status, room, minValue, maxValue,
    warrantyExpiring, page = 1, limit = 20, sortBy = 'createdAt', order = 'desc',
  } = req.query;

  const query: any = { user: req.user!.id };

  if (search) query.$text = { $search: String(search) };
  if (category) query.category = category;
  if (status) query.status = status;
  if (room) query.room = room;
  if (minValue || maxValue) {
    query.currentValue = {};
    if (minValue) query.currentValue.$gte = Number(minValue);
    if (maxValue) query.currentValue.$lte = Number(maxValue);
  }

  const skip = (Number(page) - 1) * Number(limit);
  const sortOrder = order === 'asc' ? 1 : -1;

  const [items, total] = await Promise.all([
    Item.find(query)
      .populate('room', 'name floor icon')
      .populate('warranty', 'expirationDate isExpired daysUntilExpiry')
      .sort({ [String(sortBy)]: sortOrder })
      .skip(skip)
      .limit(Number(limit)),
    Item.countDocuments(query),
  ]);

  res.json({
    success: true,
    data: items,
    pagination: {
      total,
      page: Number(page),
      pages: Math.ceil(total / Number(limit)),
      limit: Number(limit),
    },
  });
};

export const getItem = async (req: AuthRequest, res: Response): Promise<void> => {
  const item = await Item.findOne({ _id: req.params.id, user: req.user!.id })
    .populate('room')
    .populate('warranty');

  if (!item) {
    res.status(404).json({ message: 'Item not found' });
    return;
  }
  res.json({ success: true, data: item });
};

export const createItem = async (req: AuthRequest, res: Response): Promise<void> => {
  const itemData = { ...req.body, user: req.user!.id };
  const qrCode = `HI-${uuidv4().slice(0, 8).toUpperCase()}`;
  itemData.qrCode = qrCode;

  const item = await Item.create(itemData);
  res.status(201).json({ success: true, data: item });
};

export const updateItem = async (req: AuthRequest, res: Response): Promise<void> => {
  const item = await Item.findOneAndUpdate(
    { _id: req.params.id, user: req.user!.id },
    req.body,
    { new: true, runValidators: true }
  );

  if (!item) {
    res.status(404).json({ message: 'Item not found' });
    return;
  }
  res.json({ success: true, data: item });
};

export const deleteItem = async (req: AuthRequest, res: Response): Promise<void> => {
  const item = await Item.findOneAndDelete({ _id: req.params.id, user: req.user!.id });
  if (!item) {
    res.status(404).json({ message: 'Item not found' });
    return;
  }
  res.json({ success: true, message: 'Item deleted successfully' });
};

export const markItemStatus = async (req: AuthRequest, res: Response): Promise<void> => {
  const { status, incidentDate, incidentLocation, description } = req.body;

  const item = await Item.findOneAndUpdate(
    { _id: req.params.id, user: req.user!.id },
    { status, incidentDate, incidentLocation, incidentDescription: description },
    { new: true }
  );

  if (!item) {
    res.status(404).json({ message: 'Item not found' });
    return;
  }
  res.json({ success: true, data: item });
};
