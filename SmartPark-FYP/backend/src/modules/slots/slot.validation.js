import { body } from 'express-validator';

export const slotRules = [
  body().custom(() => {
    throw new Error('ParkingSlot validation is not mounted in Phase 1.');
  }),
];
