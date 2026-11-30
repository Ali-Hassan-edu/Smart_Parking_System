import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true },
    from: { type: Date, required: true },
    to: { type: Date, required: true },
    occupiedCount: { type: Number, required: true, default: 0 },
  },
  { timestamps: true, collection: 'occupancy_snapshots' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const AnalyticsSummary =
  mongoose.models.AnalyticsSummary || mongoose.model('AnalyticsSummary', schema);
