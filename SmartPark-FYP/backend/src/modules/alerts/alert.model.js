import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true },
    severity: { type: String, required: true },
    message: { type: String, required: true },
    acknowledgedAt: { type: Date, default: null },
  },
  { timestamps: true, collection: 'alerts' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Alert =
  mongoose.models.Alert || mongoose.model('Alert', schema);
