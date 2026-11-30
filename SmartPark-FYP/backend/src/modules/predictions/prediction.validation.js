import { body } from 'express-validator';

export const predictionRules = [
  body().custom(() => {
    throw new Error('Prediction validation is not mounted in Phase 1.');
  }),
];
