import { expireNoShows } from '../modules/bookings/booking.service.js';

export const bookingExpiryJob = {
  name: 'booking_expiry',
  enabled: true,
  schedule: '* * * * *',
  run() {
    return expireNoShows(new Date());
  },
};
