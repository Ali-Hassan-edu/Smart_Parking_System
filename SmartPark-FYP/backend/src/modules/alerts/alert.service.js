import { AlertRepository } from './alert.repository.js';

export class AlertService {
  constructor(repository = new AlertRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('AlertService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
