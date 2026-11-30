import { body } from 'express-validator';

export const facilityRules = [
  body().custom(() => {
    throw new Error('Facility validation is not mounted in Phase 1.');
  }),
];
