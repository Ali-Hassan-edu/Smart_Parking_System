import crypto from 'node:crypto';
import mongoose from 'mongoose';
import { HttpError } from '../../http/http_error.js';
import { publish } from '../../realtime/publisher.js';
import { Vehicle } from '../vehicles/vehicle.model.js';
import { ParkingSlot, slotAcceptsVehicle } from '../slots/slot.model.js';
import { ARRIVAL_HOLD_MS, Booking, canTransition } from './booking.model.js';
import { Ticket } from '../tickets/ticket.model.js';

function asDate(value, label) {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    throw new HttpError(400, 'INVALID_WINDOW', label + ' must be a valid time.');
  }
  return date;
}

async function refreshReservation(slotId, now = new Date()) {
  const slot = await ParkingSlot.findById(slotId);
  if (!slot || slot.operationalAvailability !== 'available') {
    return;
  }
  const reserved = slot.activeIntervals.some(
    (interval) => interval.arrivalAt <= now && interval.departureAt > now,
  );
  slot.reservationAvailability = reserved ? 'reserved' : 'available';
  await slot.save();
}

export async function createBooking({ userId, vehicleId, slotId, arrivalAt, departureAt }) {
  const arrival = asDate(arrivalAt, 'Arrival');
  const departure = asDate(departureAt, 'Departure');
  if (arrival >= departure) {
    throw new HttpError(400, 'INVALID_WINDOW', 'Departure must be after arrival.');
  }
  if (arrival.getTime() < Date.now() - 60_000) {
    throw new HttpError(400, 'INVALID_WINDOW', 'Arrival time is in the past.');
  }
  const vehicle = await Vehicle.findOne({ _id: vehicleId, userId });
  if (!vehicle) {
    throw new HttpError(404, 'VEHICLE_NOT_FOUND', 'Vehicle was not found.');
  }
  const slot = await ParkingSlot.findById(slotId);
  if (!slot) {
    throw new HttpError(404, 'SLOT_NOT_FOUND', 'Parking slot was not found.');
  }
  if (slot.operationalAvailability !== 'available') {
    throw new HttpError(409, 'SLOT_UNAVAILABLE', 'This slot is not operationally available.');
  }
  if (!slotAcceptsVehicle(slot.slotType, vehicle.type)) {
    throw new HttpError(409, 'INCOMPATIBLE_VEHICLE', 'This vehicle cannot use the selected slot.');
  }

  const bookingId = new mongoose.Types.ObjectId();
  const bookingKey = String(bookingId);
  const holdDeadline = new Date(arrival.getTime() + ARRIVAL_HOLD_MS);
  const reserved = await ParkingSlot.findOneAndUpdate(
    {
      _id: slotId,
      operationalAvailability: 'available',
      activeIntervals: {
        $not: {
          $elemMatch: {
            status: { $in: ['confirmed', 'checked_in'] },
            arrivalAt: { $lt: departure },
            departureAt: { $gt: arrival },
          },
        },
      },
    },
    {
      $push: {
        activeIntervals: {
          bookingId: bookingKey,
          arrivalAt: arrival,
          departureAt: departure,
          status: 'confirmed',
        },
      },
    },
    { returnDocument: 'after' },
  );
  if (!reserved) {
    throw new HttpError(409, 'BOOKING_CONFLICT', 'That slot is already reserved for the selected time.');
  }

  try {
    const booking = await Booking.create({
      _id: bookingId,
      userId,
      vehicleId,
      facilityId: slot.facilityId,
      slotId,
      status: 'confirmed',
      scheduledArrivalAt: arrival,
      scheduledDepartureAt: departure,
      holdDeadline,
    });
    const ticket = await Ticket.create({
      bookingId: bookingKey,
      token: crypto.randomBytes(32).toString('base64url'),
      facilityId: slot.facilityId,
      slotId,
      vehicleId,
      userId,
      arrivalAt: arrival,
      expiresAt: holdDeadline,
      status: 'unused',
    });
    await refreshReservation(slotId);
    const payload = { ...booking.toJSON(), ticket: ticket.toJSON() };
    publish(slot.facilityId, 'booking.created', { bookingId: bookingKey, slotId, facilityId: slot.facilityId });
    return payload;
  } catch (error) {
    await Booking.deleteOne({ _id: bookingId });
    await Ticket.deleteOne({ bookingId: bookingKey });
    await ParkingSlot.updateOne({ _id: slotId }, { $pull: { activeIntervals: { bookingId: bookingKey } } });
    throw error;
  }
}

export async function listBookings(user) {
  const filter = user.role === 'driver' ? { userId: user.id } : {};
  return Booking.find(filter).sort({ scheduledArrivalAt: -1 });
}

export async function getBooking(user, bookingId) {
  const booking = await Booking.findById(bookingId);
  if (!booking || (user.role === 'driver' && booking.userId !== user.id)) {
    throw new HttpError(404, 'BOOKING_NOT_FOUND', 'Booking was not found.');
  }
  const ticket = await Ticket.findOne({ bookingId });
  return { ...booking.toJSON(), ticket: ticket ? ticket.toJSON() : null };
}

export async function cancelBooking(user, bookingId) {
  const existing = await Booking.findById(bookingId);
  if (!existing || (user.role === 'driver' && existing.userId !== user.id)) {
    throw new HttpError(404, 'BOOKING_NOT_FOUND', 'Booking was not found.');
  }
  if (!canTransition(existing.status, 'cancelled')) {
    throw new HttpError(409, 'INVALID_TRANSITION', 'This booking cannot be cancelled.');
  }
  const booking = await Booking.findOneAndUpdate(
    { _id: bookingId, status: 'confirmed' },
    { status: 'cancelled' },
    { returnDocument: 'after' },
  );
  if (!booking) {
    throw new HttpError(409, 'INVALID_TRANSITION', 'This booking cannot be cancelled.');
  }
  await ParkingSlot.updateOne({ _id: booking.slotId }, { $pull: { activeIntervals: { bookingId: String(booking._id) } } });
  await refreshReservation(booking.slotId);
  publish(booking.facilityId, 'booking.cancelled', { bookingId, slotId: booking.slotId });
  return booking;
}

export async function expireNoShows(now = new Date()) {
  const due = await Booking.find({ status: 'confirmed', holdDeadline: { $lte: now } });
  const expired = [];
  for (const candidate of due) {
    const booking = await Booking.findOneAndUpdate(
      { _id: candidate._id, status: 'confirmed' },
      { status: 'expired' },
      { returnDocument: 'after' },
    );
    if (!booking) {
      continue;
    }
    await ParkingSlot.updateOne(
      { _id: booking.slotId },
      { $pull: { activeIntervals: { bookingId: String(booking._id) } } },
    );
    await Ticket.updateOne({ bookingId: String(booking._id), status: 'unused' }, { status: 'unused' });
    await refreshReservation(booking.slotId, now);
    publish(booking.facilityId, 'booking.expired', { bookingId: String(booking._id), slotId: booking.slotId });
    expired.push(booking);
  }
  return expired;
}

export async function checkAvailability({ slotId, start, end }) {
  const arrival = asDate(start, 'Arrival');
  const departure = asDate(end, 'Departure');
  const slot = await ParkingSlot.findById(slotId);
  if (!slot) {
    throw new HttpError(404, 'SLOT_NOT_FOUND', 'Parking slot was not found.');
  }
  const overlaps = slot.activeIntervals.some(
    (interval) => interval.arrivalAt < departure && interval.departureAt > arrival,
  );
  return !overlaps && slot.operationalAvailability === 'available';
}
