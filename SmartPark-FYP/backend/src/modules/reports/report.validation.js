import { body } from 'express-validator';

export const reportRules = [
  body().custom(() => {
    throw new Error('Report validation is not mounted in Phase 1.');
  }),
];
