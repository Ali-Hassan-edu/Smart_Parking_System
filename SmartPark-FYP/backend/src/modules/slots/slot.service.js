import { HttpError } from '../../http/http_error.js';
import { ParkingSlot } from './slot.model.js';

const TYPES = new Set(['car', 'motorcycle', 'ev', 'accessible', 'vip']);

export async function getSlot(id) {
  const slot = await ParkingSlot.findById(id);
  if (!slot) {
    throw new HttpError(404, 'SLOT_NOT_FOUND', 'Parking slot was not found.');
  }
  return slot;
}

export async function createSlot(body) {
  const code = String(body.code || '').trim().toUpperCase();
  if (!body.facilityId || !body.floorId || !body.zoneId || !code) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'Facility, floor, zone, and code are required.');
  }
  if (!TYPES.has(body.slotType)) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'Slot type is not supported.');
  }
  const geometry = body.geometry || { x: 0, y: 0, width: 80, height: 40 };
  try {
    return await ParkingSlot.create({
      facilityId: body.facilityId,
      floorId: body.floorId,
      zoneId: body.zoneId,
      code,
      slotType: body.slotType,
      geometry,
      sensorId: body.sensorId || null,
      operationalAvailability: body.operationalAvailability || 'available',
    });
  } catch (error) {
    if (error.code === 11000) {
      throw new HttpError(409, 'SLOT_EXISTS', 'That slot code already exists in the facility.');
    }
    throw error;
  }
}

export async function updateSlot(id, body) {
  const slot = await getSlot(id);
  if (body.operationalAvailability !== undefined) {
    if (!['available', 'out_of_service'].includes(body.operationalAvailability)) {
      throw new HttpError(400, 'VALIDATION_ERROR', 'Operational availability is invalid.');
    }
    slot.operationalAvailability = body.operationalAvailability;
    if (body.operationalAvailability === 'out_of_service') {
      slot.reservationAvailability = 'unavailable';
    }
  }
  if (body.slotType !== undefined) {
    if (!TYPES.has(body.slotType)) {
      throw new HttpError(400, 'VALIDATION_ERROR', 'Slot type is not supported.');
    }
    slot.slotType = body.slotType;
  }
  if (body.geometry) {
    slot.geometry = body.geometry;
  }
  await slot.save();
  return slot;
}
