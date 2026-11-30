import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true, index: true },
    floorId: { type: String, required: true },
    name: { type: String, required: true },
    kind: { type: String, required: true, enum: ['car', 'motorcycle'] },
  },
  { timestamps: true, collection: 'zones' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Zone = mongoose.models.Zone || mongoose.model('Zone', schema);
