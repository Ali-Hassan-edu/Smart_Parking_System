import { ParkingHistoryRepository } from './history.repository.js';

export class ParkingHistoryService {
  constructor(repository = new ParkingHistoryRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('ParkingHistoryService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
