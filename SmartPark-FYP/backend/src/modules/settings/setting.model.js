import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    key: { type: String, required: true },
    value: { type: String, required: true },
  },
  { timestamps: true, collection: 'audit_logs' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Setting =
  mongoose.models.Setting || mongoose.model('Setting', schema);
