import { body } from 'express-validator';

export const settingRules = [
  body().custom(() => {
    throw new Error('Setting validation is not mounted in Phase 1.');
  }),
];
