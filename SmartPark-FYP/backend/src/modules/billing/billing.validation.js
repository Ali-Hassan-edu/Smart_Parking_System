import { body } from 'express-validator';

export const billingRules = [
  body().custom(() => {
    throw new Error('FeeBreakdown validation is not mounted in Phase 1.');
  }),
];
