import { body } from 'express-validator';

export const layoutRules = [
  body().custom(() => {
    throw new Error('ParkingLayout validation is not mounted in Phase 1.');
  }),
];
