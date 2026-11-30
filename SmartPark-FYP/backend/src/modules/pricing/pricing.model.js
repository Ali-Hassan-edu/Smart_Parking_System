import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true },
    hourlyRateMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
    peakMultiplierBasisPoints: { type: Number, required: true, default: 10000 },
  },
  { timestamps: true, collection: 'pricing_rules' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const PricingRule =
  mongoose.models.PricingRule || mongoose.model('PricingRule', schema);
