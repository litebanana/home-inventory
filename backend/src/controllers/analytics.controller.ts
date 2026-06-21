import { Response } from 'express';
import { Item } from '../models/item.model';
import { Warranty } from '../models/warranty.model';
import { Maintenance } from '../models/maintenance.model';
import { AuthRequest } from '../middleware/auth.middleware';

export const getDashboardAnalytics = async (req: AuthRequest, res: Response): Promise<void> => {
  const userId = req.user!.id;
  const now = new Date();

  const [
    totalItems,
    totalValueAgg,
    categoryBreakdown,
    recentItems,
    warrantyStats,
    maintenanceDue,
  ] = await Promise.all([
    // Total active items
    Item.countDocuments({ user: userId, status: 'active' }),

    // Total asset value
    Item.aggregate([
      { $match: { user: userId, status: 'active' } },
      { $group: { _id: null, total: { $sum: '$currentValue' }, originalTotal: { $sum: '$purchasePrice' } } },
    ]),

    // Category breakdown
    Item.aggregate([
      { $match: { user: userId, status: 'active' } },
      {
        $group: {
          _id: '$category',
          count: { $sum: 1 },
          totalValue: { $sum: '$currentValue' },
        },
      },
      { $sort: { count: -1 } },
    ]),

    // Recently added (last 5)
    Item.find({ user: userId })
      .sort({ createdAt: -1 })
      .limit(5)
      .select('name category purchasePrice currentValue createdAt attachments'),

    // Warranty stats
    Warranty.aggregate([
      { $match: { user: userId } },
      {
        $facet: {
          active: [{ $match: { expirationDate: { $gt: now } } }, { $count: 'count' }],
          expiring30: [
            {
              $match: {
                expirationDate: {
                  $gt: now,
                  $lte: new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000),
                },
              },
            },
            { $count: 'count' },
          ],
          expired: [{ $match: { expirationDate: { $lte: now } } }, { $count: 'count' }],
        },
      },
    ]),

    // Upcoming maintenance (next 30 days)
    Maintenance.find({
      user: userId,
      nextDueDate: { $lte: new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000) },
      isCompleted: false,
    })
      .populate('item', 'name category')
      .sort({ nextDueDate: 1 })
      .limit(5),
  ]);

  const valueData = totalValueAgg[0] || { total: 0, originalTotal: 0 };
  const ws = warrantyStats[0];

  res.json({
    success: true,
    data: {
      overview: {
        totalItems,
        totalCurrentValue: valueData.total || 0,
        totalOriginalValue: valueData.originalTotal || 0,
        depreciationLoss: (valueData.originalTotal || 0) - (valueData.total || 0),
      },
      warranties: {
        active: ws?.active[0]?.count || 0,
        expiring30Days: ws?.expiring30[0]?.count || 0,
        expired: ws?.expired[0]?.count || 0,
      },
      categoryBreakdown,
      recentItems,
      maintenanceDue,
    },
  });
};

export const getSpendingAnalytics = async (req: AuthRequest, res: Response): Promise<void> => {
  const userId = req.user!.id;

  const monthlySpending = await Item.aggregate([
    { $match: { user: userId, purchaseDate: { $exists: true } } },
    {
      $group: {
        _id: {
          year: { $year: '$purchaseDate' },
          month: { $month: '$purchaseDate' },
        },
        total: { $sum: '$purchasePrice' },
        count: { $sum: 1 },
      },
    },
    { $sort: { '_id.year': -1, '_id.month': -1 } },
    { $limit: 12 },
  ]);

  res.json({ success: true, data: { monthlySpending } });
};
