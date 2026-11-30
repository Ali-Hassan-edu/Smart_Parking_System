import { body } from 'express-validator';

export const pricingRules = [
  body().custom(() => {
    throw new Error('PricingRule validation is not mounted in Phase 1.');
  }),
];
