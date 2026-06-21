import mongoose, { Document, Schema } from 'mongoose';

export type RecurrenceType = 'one_time' | 'monthly' | 'quarterly' | 'yearly' | 'custom';

export interface IMaintenanceRecord {
  date: Date;
  serviceProvider?: string;
  cost?: number;
  notes?: string;
}

export interface IMaintenance extends Document {
  user: mongoose.Types.ObjectId;
  item: mongoose.Types.ObjectId;
  title: string;
  description?: string;
  nextDueDate: Date;
  recurrence: RecurrenceType;
  customDays?: number;
  records: IMaintenanceRecord[];
  isCompleted: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const maintenanceRecordSchema = new Schema<IMaintenanceRecord>({
  date: { type: Date, required: true },
  serviceProvider: { type: String },
  cost: { type: Number, min: 0 },
  notes: { type: String },
});

const maintenanceSchema = new Schema<IMaintenance>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    item: { type: Schema.Types.ObjectId, ref: 'Item', required: true },
    title: { type: String, required: true },
    description: { type: String },
    nextDueDate: { type: Date, required: true },
    recurrence: {
      type: String,
      enum: ['one_time', 'monthly', 'quarterly', 'yearly', 'custom'],
      default: 'yearly',
    },
    customDays: { type: Number },
    records: [maintenanceRecordSchema],
    isCompleted: { type: Boolean, default: false },
  },
  { timestamps: true }
);

maintenanceSchema.index({ user: 1, nextDueDate: 1 });

export const Maintenance = mongoose.model<IMaintenance>('Maintenance', maintenanceSchema);
