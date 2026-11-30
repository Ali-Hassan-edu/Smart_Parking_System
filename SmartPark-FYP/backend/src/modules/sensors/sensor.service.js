import { SensorRepository } from './sensor.repository.js';

export class SensorService {
  constructor(repository = new SensorRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('SensorService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
