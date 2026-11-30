import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    userId: { type: String, required: true },
    balanceMinor: { type: Number, required: true, default: 0 },
    currency: { type: String, required: true, default: 'USD' },
  },
  { timestamps: true, collection: 'wallets' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Wallet =
  mongoose.models.Wallet || mongoose.model('Wallet', schema);
