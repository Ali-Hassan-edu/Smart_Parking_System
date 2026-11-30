import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true },
    title: { type: String, required: true },
    generatedAt: { type: Date, default: null },
  },
  { timestamps: true, collection: 'reports' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Report =
  mongoose.models.Report || mongoose.model('Report', schema);
