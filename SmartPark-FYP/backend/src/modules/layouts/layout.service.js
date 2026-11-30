import { ParkingLayoutRepository } from './layout.repository.js';

export class ParkingLayoutService {
  constructor(repository = new ParkingLayoutRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('ParkingLayoutService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
