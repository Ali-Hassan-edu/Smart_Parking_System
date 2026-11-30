import { asyncHandler } from '../../http/async_handler.js';
import { createSlot, getSlot, updateSlot } from './slot.service.js';
import { ParkingSlot } from './slot.model.js';

export const list = asyncHandler(async (req, res) => {
  const filter = req.query.facilityId ? { facilityId: req.query.facilityId } : {};
  const slots = await ParkingSlot.find(filter).sort({ code: 1 });
  res.status(200).json({ success: true, data: slots });
});

export const getOne = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await getSlot(req.params.slotId) });
});

export const create = asyncHandler(async (req, res) => {
  res.status(201).json({ success: true, data: await createSlot(req.body) });
});

export const update = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await updateSlot(req.params.slotId, req.body) });
});
