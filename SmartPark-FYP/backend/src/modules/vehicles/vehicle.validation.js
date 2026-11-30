import { body } from 'express-validator';

export const vehicleRules = [
  body().custom(() => {
    throw new Error('Vehicle validation is not mounted in Phase 1.');
  }),
];
