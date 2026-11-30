import { body } from 'express-validator';

export const historyRules = [
  body().custom(() => {
    throw new Error('ParkingHistory validation is not mounted in Phase 1.');
  }),
];
