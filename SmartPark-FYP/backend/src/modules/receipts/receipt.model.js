import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    paymentId: { type: String, required: true },
    sessionId: { type: String, required: true },
    amountMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
    issuedAt: { type: Date, required: true },
  },
  { timestamps: true, collection: 'receipts' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Receipt =
  mongoose.models.Receipt || mongoose.model('Receipt', schema);
