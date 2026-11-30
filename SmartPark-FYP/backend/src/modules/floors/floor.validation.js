import { body } from 'express-validator';

export const floorRules = [
  body().custom(() => {
    throw new Error('Floor validation is not mounted in Phase 1.');
  }),
];
