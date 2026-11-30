import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    bookingId: { type: String, required: true, unique: true },
    token: { type: String, required: true, unique: true },
    facilityId: { type: String, required: true },
    slotId: { type: String, required: true },
    vehicleId: { type: String, required: true },
    userId: { type: String, required: true, index: true },
    arrivalAt: { type: Date, required: true },
    expiresAt: { type: Date, required: true },
    status: { type: String, required: true, enum: ['unused', 'used'], default: 'unused' },
  },
  { timestamps: true, collection: 'tickets' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Ticket = mongoose.models.Ticket || mongoose.model('Ticket', schema);
