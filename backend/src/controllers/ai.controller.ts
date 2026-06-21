import { Response } from 'express';
import axios from 'axios';
import { AuthRequest } from '../middleware/auth.middleware';
import { Item } from '../models/item.model';
import { Warranty } from '../models/warranty.model';

const AI_SERVICE_URL = process.env.AI_SERVICE_URL || 'http://localhost:8000';

export const scanReceipt = async (req: AuthRequest, res: Response): Promise<void> => {
  if (!req.file) {
    res.status(400).json({ message: 'No image file provided' });
    return;
  }

  try {
    const response = await axios.post(`${AI_SERVICE_URL}/scan-receipt`, {
      image_url: (req.file as any).path,
    });

    res.json({ success: true, data: response.data });
  } catch (error) {
    console.error('AI Service error:', error);
    res.status(500).json({ message: 'AI service unavailable' });
  }
};

export const categorizeItem = async (req: AuthRequest, res: Response): Promise<void> => {
  const { image_url, item_name } = req.body;

  try {
    const response = await axios.post(`${AI_SERVICE_URL}/categorize`, {
      image_url,
      item_name,
    });

    res.json({ success: true, data: response.data });
  } catch (error) {
    res.status(500).json({ message: 'AI service unavailable' });
  }
};

export const warrantyAssistant = async (req: AuthRequest, res: Response): Promise<void> => {
  const { query } = req.body;
  const userId = req.user!.id;

  // Fetch user's warranty context
  const warranties = await Warranty.find({ user: userId })
    .populate('item', 'name brand model category')
    .lean();

  const context = warranties.map((w) => ({
    item: (w.item as any)?.name,
    brand: (w.item as any)?.brand,
    expirationDate: w.expirationDate,
    daysLeft: Math.ceil((w.expirationDate.getTime() - Date.now()) / 86400000),
  }));

  try {
    const response = await axios.post(`${AI_SERVICE_URL}/warranty-assistant`, {
      query,
      context,
    });

    res.json({ success: true, data: response.data });
  } catch (error) {
    res.status(500).json({ message: 'AI service unavailable' });
  }
};

export const estimateValue = async (req: AuthRequest, res: Response): Promise<void> => {
  const { name, brand, model, category, purchaseDate, purchasePrice, condition } = req.body;

  try {
    const response = await axios.post(`${AI_SERVICE_URL}/estimate-value`, {
      name, brand, model, category, purchaseDate, purchasePrice, condition,
    });

    res.json({ success: true, data: response.data });
  } catch (error) {
    res.status(500).json({ message: 'AI service unavailable' });
  }
};
