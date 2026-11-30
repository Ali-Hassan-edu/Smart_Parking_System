import { ParkingLayout } from './layout.model.js';

export class ParkingLayoutRepository {
  async execute() {
    if (ParkingLayout.modelName !== 'ParkingLayout') {
      throw new Error('Unexpected ParkingLayout model.');
    }
    throw Object.assign(new Error('ParkingLayoutRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
