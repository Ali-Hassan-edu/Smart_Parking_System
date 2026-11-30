import { ParkingSessionRepository } from './session.repository.js';

export class ParkingSessionService {
  constructor(repository = new ParkingSessionRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('ParkingSessionService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
