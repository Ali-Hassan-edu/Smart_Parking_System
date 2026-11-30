import { body } from 'express-validator';

export const receiptRules = [
  body().custom(() => {
    throw new Error('Receipt validation is not mounted in Phase 1.');
  }),
];
