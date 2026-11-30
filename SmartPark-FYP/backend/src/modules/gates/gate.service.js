import { GateRepository } from './gate.repository.js';

export class GateService {
  constructor(repository = new GateRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('GateService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
