import { asyncHandler } from '../../http/async_handler.js';
import { createVehicle, listVehicles, removeVehicle, updateVehicle } from './vehicle.service.js';

export const list = asyncHandler(async (req, res) => {
  const vehicles = await listVehicles(req.user.id);
  res.status(200).json({ success: true, data: vehicles });
});

export const create = asyncHandler(async (req, res) => {
  const vehicle = await createVehicle(req.user.id, req.body);
  res.status(201).json({ success: true, data: vehicle });
});

export const getOne = asyncHandler(async (req, res) => {
  const vehicles = await listVehicles(req.user.id);
  const vehicle = vehicles.find((item) => String(item._id) === req.params.vehicleId);
  if (!vehicle) {
    res.status(404).json({ success: false, error: { code: 'VEHICLE_NOT_FOUND', message: 'Vehicle was not found.' } });
    return;
  }
  res.status(200).json({ success: true, data: vehicle });
});

export const update = asyncHandler(async (req, res) => {
  const vehicle = await updateVehicle(req.user.id, req.params.vehicleId, req.body);
  res.status(200).json({ success: true, data: vehicle });
});

export const remove = asyncHandler(async (req, res) => {
  await removeVehicle(req.user.id, req.params.vehicleId);
  res.status(200).json({ success: true, data: { deleted: true } });
});
