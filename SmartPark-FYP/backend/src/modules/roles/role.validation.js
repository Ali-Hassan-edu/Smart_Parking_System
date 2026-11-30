import { body } from 'express-validator';

export const roleRules = [
  body().custom(() => {
    throw new Error('Role validation is not mounted in Phase 1.');
  }),
];
