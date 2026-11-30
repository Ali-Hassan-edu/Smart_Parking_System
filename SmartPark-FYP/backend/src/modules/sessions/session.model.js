import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    bookingId: { type: String, default: null },
    vehicleId: { type: String, required: true },
    slotId: { type: String, required: true },
    status: { type: String, required: true },
    enteredAt: { type: Date, default: null },
    exitedAt: { type: Date, default: null },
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

export const ParkingSession =
  mongoose.models.ParkingSession || mongoose.model('ParkingSession', schema);
