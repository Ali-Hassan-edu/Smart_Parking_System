import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    sessionId: { type: String, required: true },
    amountMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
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

export const FeeBreakdown =
  mongoose.models.FeeBreakdown || mongoose.model('FeeBreakdown', schema);
