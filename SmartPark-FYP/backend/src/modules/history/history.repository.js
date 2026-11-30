import { ParkingHistory } from './history.model.js';

export class ParkingHistoryRepository {
  async execute() {
    if (ParkingHistory.modelName !== 'ParkingHistory') {
      throw new Error('Unexpected ParkingHistory model.');
    }
    throw Object.assign(new Error('ParkingHistoryRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
