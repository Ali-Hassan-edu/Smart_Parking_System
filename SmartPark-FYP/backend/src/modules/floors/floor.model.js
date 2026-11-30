import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true, index: true },
    name: { type: String, required: true },
    level: { type: Number, required: true },
  },
  { timestamps: true, collection: 'floors' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Floor = mongoose.models.Floor || mongoose.model('Floor', schema);
