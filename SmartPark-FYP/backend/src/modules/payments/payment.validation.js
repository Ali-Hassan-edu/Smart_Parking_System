import { body } from 'express-validator';

export const paymentRules = [
  body().custom(() => {
    throw new Error('Payment validation is not mounted in Phase 1.');
  }),
];
