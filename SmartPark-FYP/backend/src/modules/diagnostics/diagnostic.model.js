import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    sensorId: { type: String, required: true },
    summary: { type: String, required: true },
    recordedAt: { type: Date, required: true },
  },
  { timestamps: true, collection: 'sensor_events' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const SensorDiagnostic =
  mongoose.models.SensorDiagnostic || mongoose.model('SensorDiagnostic', schema);
