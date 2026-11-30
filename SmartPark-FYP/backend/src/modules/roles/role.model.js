import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    name: { type: String, required: true },
    permissions: { type: [String], default: [] },
  },
  { timestamps: true, collection: 'roles' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Role =
  mongoose.models.Role || mongoose.model('Role', schema);
