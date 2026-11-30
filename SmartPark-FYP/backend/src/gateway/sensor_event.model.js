import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    eventId: { type: String, required: true, unique: true },
    eventType: { type: String, required: true },
    source: { type: String, required: true },
    facilityId: { type: String, required: true, index: true },
    deviceId: { type: String, required: true },
    timestamp: { type: Date, required: true },
    sequence: { type: Number, required: true },
    schemaVersion: { type: Number, required: true },
    payload: { type: mongoose.Schema.Types.Mixed, required: true },
  },
  { timestamps: true, collection: 'sensor_events' },
);

export const SensorEvent = mongoose.models.SensorEvent || mongoose.model('SensorEvent', schema);
