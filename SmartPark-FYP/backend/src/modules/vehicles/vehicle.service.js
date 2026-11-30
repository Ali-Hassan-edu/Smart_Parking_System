import { HttpError } from '../../http/http_error.js';
import { Vehicle } from './vehicle.model.js';

const TYPES = new Set(['car', 'motorcycle', 'ev']);

function normalize(body) {
  const registrationNumber = String(body.registrationNumber || '').trim().toUpperCase();
  const type = String(body.type || '').toLowerCase();
  if (!registrationNumber) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'Registration number is required.');
  }
  if (!TYPES.has(type)) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'Vehicle type must be car, motorcycle, or ev.');
  }
  for (const field of ['make', 'model', 'color']) {
    if (!String(body[field] || '').trim()) {
      throw new HttpError(400, 'VALIDATION_ERROR', field + ' is required.');
    }
  }
  return {
    registrationNumber,
    type,
    make: String(body.make).trim(),
    model: String(body.model).trim(),
    color: String(body.color).trim(),
  };
}

export async function listVehicles(userId) {
  return Vehicle.find({ userId }).sort({ isDefault: -1, createdAt: 1 });
}

export async function createVehicle(userId, body) {
  const fields = normalize(body);
  const existingCount = await Vehicle.countDocuments({ userId });
  const isDefault = existingCount === 0 || body.isDefault === true;
  if (isDefault) {
    await Vehicle.updateMany({ userId }, { isDefault: false });
  }
  try {
    return await Vehicle.create({ ...fields, userId, isDefault });
  } catch (error) {
    if (error.code === 11000) {
      throw new HttpError(409, 'VEHICLE_EXISTS', 'That registration number is already saved.');
    }
    throw error;
  }
}

async function ownVehicle(userId, vehicleId) {
  const vehicle = await Vehicle.findOne({ _id: vehicleId, userId });
  if (!vehicle) {
    throw new HttpError(404, 'VEHICLE_NOT_FOUND', 'Vehicle was not found.');
  }
  return vehicle;
}

export async function updateVehicle(userId, vehicleId, body) {
  const vehicle = await ownVehicle(userId, vehicleId);
  const fields = normalize({ ...vehicle.toObject(), ...body });
  if (body.isDefault === true) {
    await Vehicle.updateMany({ userId }, { isDefault: false });
    fields.isDefault = true;
  }
  Object.assign(vehicle, fields);
  try {
    await vehicle.save();
  } catch (error) {
    if (error.code === 11000) {
      throw new HttpError(409, 'VEHICLE_EXISTS', 'That registration number is already saved.');
    }
    throw error;
  }
  return vehicle;
}

export async function removeVehicle(userId, vehicleId) {
  const vehicle = await ownVehicle(userId, vehicleId);
  await vehicle.deleteOne();
  if (vehicle.isDefault) {
    const next = await Vehicle.findOne({ userId }).sort({ createdAt: 1 });
    if (next) {
      next.isDefault = true;
      await next.save();
    }
  }
}
