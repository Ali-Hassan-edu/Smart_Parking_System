import { body } from 'express-validator';

export const authRules = [
  body().custom(() => {
    throw new Error('AuthAccount validation is not mounted in Phase 1.');
  }),
];
