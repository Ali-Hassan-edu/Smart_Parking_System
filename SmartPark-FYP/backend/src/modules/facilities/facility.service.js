import { HttpError } from '../../http/http_error.js';
import { Facility } from './facility.model.js';
import { ParkingSlot } from '../slots/slot.model.js';

export async function listFacilities() {
  return Facility.find().sort({ name: 1 });
}

export async function getFacility(id) {
  const facility = await Facility.findById(id);
  if (!facility) {
    throw new HttpError(404, 'FACILITY_NOT_FOUND', 'Facility was not found.');
  }
  return facility;
}

export async function createFacility(body) {
  if (!String(body.name || '').trim()) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'Facility name is required.');
  }
  return Facility.create({ name: String(body.name).trim(), address: body.address || '' });
}

export async function updateFacility(id, body) {
  const facility = await getFacility(id);
  if (body.name !== undefined) {
    if (!String(body.name).trim()) {
      throw new HttpError(400, 'VALIDATION_ERROR', 'Facility name is required.');
    }
    facility.name = String(body.name).trim();
  }
  if (body.address !== undefined) {
    facility.address = String(body.address);
  }
  await facility.save();
  return facility;
}

export async function listFacilitySlots(facilityId) {
  await getFacility(facilityId);
  return ParkingSlot.find({ facilityId }).sort({ code: 1 });
}
