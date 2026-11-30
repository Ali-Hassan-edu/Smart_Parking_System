import { body } from 'express-validator';

export const gateRules = [
  body().custom(() => {
    throw new Error('Gate validation is not mounted in Phase 1.');
  }),
];
