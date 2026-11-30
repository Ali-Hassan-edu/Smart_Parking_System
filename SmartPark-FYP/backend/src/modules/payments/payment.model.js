import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    sessionId: { type: String, required: true },
    walletId: { type: String, required: true },
    amountMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
    status: { type: String, required: true },
  },
  { timestamps: true, collection: 'payments' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Payment =
  mongoose.models.Payment || mongoose.model('Payment', schema);
