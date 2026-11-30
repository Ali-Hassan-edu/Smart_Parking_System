import { asyncHandler } from '../../http/async_handler.js';
import { HttpError } from '../../http/http_error.js';
import { Ticket } from './ticket.model.js';

export const getOne = asyncHandler(async (req, res) => {
  const ticket = await Ticket.findById(req.params.ticketId);
  if (!ticket || (req.user.role === 'driver' && ticket.userId !== req.user.id)) {
    throw new HttpError(404, 'TICKET_NOT_FOUND', 'Ticket was not found.');
  }
  res.status(200).json({ success: true, data: ticket });
});

export const byBooking = asyncHandler(async (req, res) => {
  const ticket = await Ticket.findOne({ bookingId: req.params.bookingId });
  if (!ticket || (req.user.role === 'driver' && ticket.userId !== req.user.id)) {
    throw new HttpError(404, 'TICKET_NOT_FOUND', 'Ticket was not found.');
  }
  res.status(200).json({
    success: true,
    data: {
      token: ticket.token,
      bookingId: ticket.bookingId,
      slotId: ticket.slotId,
      vehicleId: ticket.vehicleId,
      arrivalAt: ticket.arrivalAt,
      expiresAt: ticket.expiresAt,
      status: ticket.status,
    },
  });
});

export const validate = asyncHandler(async (req, res) => {
  const ticket = await Ticket.findOne({ token: req.body.token });
  if (!ticket) {
    throw new HttpError(404, 'TICKET_NOT_FOUND', 'Ticket was not found.');
  }
  const valid = ticket.status === 'unused' && ticket.expiresAt.getTime() >= Date.now();
  res.status(200).json({
    success: true,
    data: {
      valid,
      bookingId: ticket.bookingId,
      slotId: ticket.slotId,
      status: ticket.status,
      expiresAt: ticket.expiresAt,
    },
  });
});
