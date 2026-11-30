import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true, index: true },
    slotId: { type: String, required: true },
    deviceId: { type: String, required: true, unique: true },
    healthStatus: {
      type: String,
      required: true,
      enum: ['unknown', 'healthy', 'degraded', 'offline', 'fault'],
      default: 'unknown',
    },
    confirmedOccupancy: { type: String, required: true, enum: ['empty', 'occupied'], default: 'empty' },
    pendingOccupancy: { type: String, default: null },
    pendingCount: { type: Number, required: true, default: 0 },
    lastSequence: { type: Number, required: true, default: 0 },
    lastRawReading: { type: Boolean, default: null },
    lastReadingAt: { type: Date, default: null },
    lastHeartbeatAt: { type: Date, default: null },
  },
  { timestamps: true, collection: 'sensors' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Sensor = mongoose.models.Sensor || mongoose.model('Sensor', schema);
