import mongoose, { Document, Schema } from 'mongoose';

export interface IWarranty extends Document {
  user: mongoose.Types.ObjectId;
  item: mongoose.Types.ObjectId;
  startDate: Date;
  expirationDate: Date;
  coverageDetails?: string;
  serviceCenterName?: string;
  serviceCenterPhone?: string;
  serviceCenterEmail?: string;
  warrantyCardUrl?: string;
  isExpired: boolean;
  daysUntilExpiry: number;
  createdAt: Date;
  updatedAt: Date;
}

const warrantySchema = new Schema<IWarranty>(
  {
    user: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    item: { type: Schema.Types.ObjectId, ref: 'Item', required: true },
    startDate: { type: Date, required: true },
    expirationDate: { type: Date, required: true },
    coverageDetails: { type: String },
    serviceCenterName: { type: String },
    serviceCenterPhone: { type: String },
    serviceCenterEmail: { type: String },
    warrantyCardUrl: { type: String },
  },
  {
    timestamps: true,
    toJSON: { virtuals: true },
    toObject: { virtuals: true },
  }
);

// Virtual: is expired?
warrantySchema.virtual('isExpired').get(function () {
  return new Date() > this.expirationDate;
});

// Virtual: days until expiry
warrantySchema.virtual('daysUntilExpiry').get(function () {
  const diff = this.expirationDate.getTime() - Date.now();
  return Math.ceil(diff / (1000 * 60 * 60 * 24));
});

warrantySchema.index({ user: 1, expirationDate: 1 });
warrantySchema.index({ item: 1 });

export const Warranty = mongoose.model<IWarranty>('Warranty', warrantySchema);
