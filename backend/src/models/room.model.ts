import mongoose, { Document, Schema } from 'mongoose';

export interface IRoom extends Document {
  user: mongoose.Types.ObjectId;
  name: string;
  floor: string;
  icon?: string;
  color?: string;
  itemCount?: number;
}

const roomSchema = new Schema<IRoom>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    name: { type: String, required: true, trim: true },
    floor: { type: String, default: 'Ground Floor' },
    icon: { type: String, default: '🏠' },
    color: { type: String, default: '#C4714F' },
  },
  {
    timestamps: true,
    toJSON: { virtuals: true },
    toObject: { virtuals: true },
  }
);

export const Room = mongoose.model<IRoom>('Room', roomSchema);
