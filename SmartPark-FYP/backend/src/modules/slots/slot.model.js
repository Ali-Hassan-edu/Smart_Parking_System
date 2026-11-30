import mongoose from 'mongoose';

const intervalSchema = new mongoose.Schema(
  {
    bookingId: { type: String, required: true },
    arrivalAt: { type: Date, required: true },
    departureAt: { type: Date, required: true },
    status: { type: String, required: true },
  },
  { _id: false },
);

const geometrySchema = new mongoose.Schema(
  {
    x: { type: Number, required: true },
    y: { type: Number, required: true },
    width: { type: Number, required: true },
    height: { type: Number, required: true },
  },
  { _id: false },
);

const schema = new mongoose.Schema(
  {
    facilityId: { type: String, required: true },
    floorId: { type: String, required: true },
    zoneId: { type: String, required: true },
    code: { type: String, required: true },
    slotType: { type: String, required: true, enum: ['car', 'motorcycle', 'ev', 'accessible', 'vip'] },
    physicalOccupancy: { type: String, required: true, enum: ['empty', 'occupied'], default: 'empty' },
    reservationAvailability: {
      type: String,
      required: true,
      enum: ['available', 'reserved', 'unavailable'],
      default: 'available',
    },
    operationalAvailability: {
      type: String,
      required: true,
      enum: ['available', 'out_of_service'],
      default: 'available',
    },
    sensorHealth: {
      type: String,
      required: true,
      enum: ['unknown', 'healthy', 'degraded', 'offline', 'fault'],
      default: 'unknown',
    },
    sensorId: { type: String, default: null },
    geometry: { type: geometrySchema, required: true },
    activeIntervals: { type: [intervalSchema], default: [] },
  },
  { timestamps: true, collection: 'parking_slots' },
);

schema.index({ facilityId: 1, code: 1 }, { unique: true });

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    delete ret.activeIntervals;
    return ret;
  },
});

export const ParkingSlot = mongoose.models.ParkingSlot || mongoose.model('ParkingSlot', schema);

export function slotAcceptsVehicle(slotType, vehicleType) {
  if (slotType === 'car') return vehicleType === 'car' || vehicleType === 'ev';
  if (slotType === 'motorcycle') return vehicleType === 'motorcycle';
  if (slotType === 'ev') return vehicleType === 'ev';
  return slotType === vehicleType;
}
