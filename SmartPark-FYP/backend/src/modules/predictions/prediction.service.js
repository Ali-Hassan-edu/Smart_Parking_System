import { PredictionRepository } from './prediction.repository.js';

export class PredictionService {
  constructor(repository = new PredictionRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('PredictionService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
