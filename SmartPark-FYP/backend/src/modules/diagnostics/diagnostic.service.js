import { SensorDiagnosticRepository } from './diagnostic.repository.js';

export class SensorDiagnosticService {
  constructor(repository = new SensorDiagnosticRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('SensorDiagnosticService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
