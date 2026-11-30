import { Booking } from './booking.model.js';

export class BookingRepository {
  async execute() {
    if (Booking.modelName !== 'Booking') {
      throw new Error('Unexpected Booking model.');
    }
    throw Object.assign(new Error('BookingRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
