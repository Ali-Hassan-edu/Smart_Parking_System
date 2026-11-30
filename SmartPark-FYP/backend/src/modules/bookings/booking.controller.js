import { asyncHandler } from '../../http/async_handler.js';
import { cancelBooking, checkAvailability, createBooking, getBooking, listBookings } from './booking.service.js';
import { notImplemented } from '../../middleware/not_implemented.js';

export const list = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await listBookings(req.user) });
});

export const create = asyncHandler(async (req, res) => {
  const booking = await createBooking({
    userId: req.user.id,
    vehicleId: req.body.vehicleId,
    slotId: req.body.slotId,
    arrivalAt: req.body.scheduledArrivalAt,
    departureAt: req.body.scheduledDepartureAt,
  });
  res.status(201).json({ success: true, data: booking });
});

export const availability = asyncHandler(async (req, res) => {
  const available = await checkAvailability({
    slotId: req.body.slotId,
    start: req.body.scheduledArrivalAt,
    end: req.body.scheduledDepartureAt,
  });
  res.status(200).json({ success: true, data: { available } });
});

export const getOne = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await getBooking(req.user, req.params.bookingId) });
});

export const cancel = asyncHandler(async (req, res) => {
  res.status(200).json({ success: true, data: await cancelBooking(req.user, req.params.bookingId) });
});

export const extend = notImplemented;
