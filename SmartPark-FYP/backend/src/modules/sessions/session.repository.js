import { ParkingSession } from './session.model.js';

export class ParkingSessionRepository {
  async execute() {
    if (ParkingSession.modelName !== 'ParkingSession') {
      throw new Error('Unexpected ParkingSession model.');
    }
    throw Object.assign(new Error('ParkingSessionRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
