import { ParkingSlot } from './slot.model.js';

export class ParkingSlotRepository {
  async execute() {
    if (ParkingSlot.modelName !== 'ParkingSlot') {
      throw new Error('Unexpected ParkingSlot model.');
    }
    throw Object.assign(new Error('ParkingSlotRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
