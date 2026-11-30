import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    userId: { type: String, required: true },
    sessionId: { type: String, required: true },
    facilityId: { type: String, required: true },
    completedAt: { type: Date, required: true },
  },
  { timestamps: true, collection: 'parking_sessions' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const ParkingHistory =
  mongoose.models.ParkingHistory || mongoose.model('ParkingHistory', schema);
