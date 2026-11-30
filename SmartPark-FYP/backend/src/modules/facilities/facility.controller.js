import { asyncHandler } from '../../http/async_handler.js';
import { createFacility, getFacility, listFacilities, listFacilitySlots, updateFacility } from './facility.service.js';

export const list = asyncHandler(async (_req, res) => {
  res.status(200).json({ success: true, data: await listFacilities() });
});

export const getOne = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await getFacility(req.params.facilityId) });
});

export const slots = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await listFacilitySlots(req.params.facilityId) });
});

export const create = asyncHandler(async (req, res) => {
  res.status(201).json({ success: true, data: await createFacility(req.body) });
});

export const update = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await updateFacility(req.params.facilityId, req.body) });
});
