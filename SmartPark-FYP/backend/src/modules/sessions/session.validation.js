import { body } from 'express-validator';

export const sessionRules = [
  body().custom(() => {
    throw new Error('ParkingSession validation is not mounted in Phase 1.');
  }),
];
