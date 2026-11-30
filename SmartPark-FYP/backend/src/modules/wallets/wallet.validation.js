import { body } from 'express-validator';

export const walletRules = [
  body().custom(() => {
    throw new Error('Wallet validation is not mounted in Phase 1.');
  }),
];
