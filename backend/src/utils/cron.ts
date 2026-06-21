import cron from 'node-cron';
import { Warranty } from '../models/warranty.model';

export const startWarrantyNotificationCron = () => {
  // Runs every day at 9 AM
  cron.schedule('0 9 * * *', async () => {
    console.log('⏰ Running warranty expiry check...');

    const now = new Date();
    const thresholds = [90, 30, 7]; // days

    for (const days of thresholds) {
      const targetDate = new Date(now.getTime() + days * 24 * 60 * 60 * 1000);
      const start = new Date(targetDate);
      start.setHours(0, 0, 0, 0);
      const end = new Date(targetDate);
      end.setHours(23, 59, 59, 999);

      const expiring = await Warranty.find({
        expirationDate: { $gte: start, $lte: end },
      }).populate('item', 'name').populate('user', 'name email');

      for (const warranty of expiring) {
        console.log(
          `📧 [Notify] Warranty for "${(warranty.item as any)?.name}" expires in ${days} days — user: ${(warranty.user as any)?.email}`
        );
        // TODO: Send push notification or email here
      }
    }
  });

  console.log('✅ Warranty cron job started (runs daily at 9 AM)');
};
