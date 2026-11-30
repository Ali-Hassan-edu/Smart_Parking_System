import mongoose from 'mongoose';

export const BOOKING_STATUSES = ['confirmed', 'checked_in', 'completed', 'cancelled', 'expired'];
export const ARRIVAL_HOLD_MS = 15 * 60 * 1000;

const schema = new mongoose.Schema(
  {
    userId: { type: String, required: true, index: true },
    vehicleId: { type: String, required: true },
    facilityId: { type: String, required: true, index: true },
    slotId: { type: String, required: true, index: true },
    status: { type: String, required: true, enum: BOOKING_STATUSES },
    scheduledArrivalAt: { type: Date, required: true },
    scheduledDepartureAt: { type: Date, required: true },
    holdDeadline: { type: Date, required: true },
  },
  { timestamps: true, collection: 'bookings' },
);

schema.index({ status: 1, holdDeadline: 1 });

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const Booking = mongoose.models.Booking || mongoose.model('Booking', schema);

const transitions = {
  confirmed: ['checked_in', 'cancelled', 'expired'],
  checked_in: ['completed'],
  completed: [],
  cancelled: [],
  expired: [],
};

export function canTransition(from, to) {
  return (transitions[from] || []).includes(to);
}
