import { body } from 'express-validator';

export const bookingRules = [
  body().custom(() => {
    throw new Error('Booking validation is not mounted in Phase 1.');
  }),
];
