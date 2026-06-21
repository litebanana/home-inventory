import mongoose, { Document, Schema } from 'mongoose';

export type ItemCategory =
  | 'electronics'
  | 'appliances'
  | 'furniture'
  | 'vehicles'
  | 'clothing'
  | 'jewelry'
  | 'watches'
  | 'collectibles'
  | 'sports'
  | 'tools'
  | 'documents'
  | 'others';

export type ItemCondition = 'new' | 'excellent' | 'good' | 'fair' | 'poor';
export type ItemStatus = 'active' | 'lost' | 'stolen' | 'damaged' | 'sold' | 'disposed';

export interface IAttachment {
  type: 'photo' | 'receipt' | 'warranty_card' | 'manual' | 'invoice';
  url: string;
  publicId: string;
  name: string;
}

export interface IItem extends Document {
  user: mongoose.Types.ObjectId;
  name: string;
  brand?: string;
  model?: string;
  serialNumber?: string;
  category: ItemCategory;
  purchaseDate?: Date;
  purchaseLocation?: string;
  purchasePrice?: number;
  currentValue?: number;
  condition: ItemCondition;
  quantity: number;
  notes?: string;
  room?: mongoose.Types.ObjectId;
  status: ItemStatus;
  attachments: IAttachment[];
  qrCode?: string;
  tags: string[];
  warranty?: mongoose.Types.ObjectId;
  createdAt: Date;
  updatedAt: Date;
}

const attachmentSchema = new Schema<IAttachment>({
  type: {
    type: String,
    enum: ['photo', 'receipt', 'warranty_card', 'manual', 'invoice'],
    required: true,
  },
  url: { type: String, required: true },
  publicId: { type: String, required: true },
  name: { type: String, required: true },
});

const itemSchema = new Schema<IItem>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    name: { type: String, required: true, trim: true },
    brand: { type: String, trim: true },
    model: { type: String, trim: true },
    serialNumber: { type: String, trim: true },
    category: {
      type: String,
      enum: [
        'electronics', 'appliances', 'furniture', 'vehicles',
        'clothing', 'jewelry', 'watches', 'collectibles',
        'sports', 'tools', 'documents', 'others',
      ],
      default: 'others',
    },
    purchaseDate: { type: Date },
    purchaseLocation: { type: String, trim: true },
    purchasePrice: { type: Number, min: 0 },
    currentValue: { type: Number, min: 0 },
    condition: {
      type: String,
      enum: ['new', 'excellent', 'good', 'fair', 'poor'],
      default: 'good',
    },
    quantity: { type: Number, default: 1, min: 1 },
    notes: { type: String },
    room: { type: Schema.Types.ObjectId, ref: 'Room' },
    status: {
      type: String,
      enum: ['active', 'lost', 'stolen', 'damaged', 'sold', 'disposed'],
      default: 'active',
    },
    attachments: [attachmentSchema],
    qrCode: { type: String },
    tags: [{ type: String }],
    warranty: { type: Schema.Types.ObjectId, ref: 'Warranty' },
  },
  { timestamps: true }
);

// Indexes for fast querying
itemSchema.index({ user: 1, category: 1 });
itemSchema.index({ user: 1, status: 1 });
itemSchema.index({ user: 1, name: 'text', brand: 'text', model: 'text' });

export const Item = mongoose.model<IItem>('Item', itemSchema);
