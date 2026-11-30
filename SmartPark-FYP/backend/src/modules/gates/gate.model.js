import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true, index: true },
    code: { type: String, required: true },
    direction: { type: String, required: true, enum: ['entry', 'exit'] },
    status: { type: String, required: true, enum: ['closed', 'open'], default: 'closed' },
    position: {
      x: { type: Number, required: true },
      y: { type: Number, required: true },
    },
  },
  { timestamps: true, collection: 'gates' },
);

schema.index({ facilityId: 1, code: 1 }, { unique: true });

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Gate = mongoose.models.Gate || mongoose.model('Gate', schema);
