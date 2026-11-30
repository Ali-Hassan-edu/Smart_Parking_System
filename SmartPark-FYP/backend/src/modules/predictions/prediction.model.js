import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true },
    weekday: { type: Number, required: true },
    hour: { type: Number, required: true },
    predictedOccupied: { type: Number, required: true },
    confirmedOccupied: { type: Number, default: null },
  },
  { timestamps: true, collection: 'predictions' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Prediction =
  mongoose.models.Prediction || mongoose.model('Prediction', schema);
