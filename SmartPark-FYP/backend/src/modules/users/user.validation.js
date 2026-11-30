import { body } from 'express-validator';

export const userRules = [
  body().custom(() => {
    throw new Error('User validation is not mounted in Phase 1.');
  }),
];
