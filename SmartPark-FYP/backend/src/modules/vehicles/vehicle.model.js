import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    userId: { type: String, required: true, index: true },
    registrationNumber: { type: String, required: true, uppercase: true, trim: true },
    type: { type: String, required: true, enum: ['car', 'motorcycle', 'ev'] },
    make: { type: String, required: true, trim: true },
    model: { type: String, required: true, trim: true },
    color: { type: String, required: true, trim: true },
    isDefault: { type: Boolean, required: true, default: false },
  },
  { timestamps: true, collection: 'vehicles' },
);

schema.index({ userId: 1, registrationNumber: 1 }, { unique: true });

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Vehicle = mongoose.models.Vehicle || mongoose.model('Vehicle', schema);
