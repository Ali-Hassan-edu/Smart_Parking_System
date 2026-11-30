import { body } from 'express-validator';

export const alertRules = [
  body().custom(() => {
    throw new Error('Alert validation is not mounted in Phase 1.');
  }),
];
