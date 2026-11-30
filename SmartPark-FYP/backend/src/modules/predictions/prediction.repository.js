import { Prediction } from './prediction.model.js';

export class PredictionRepository {
  async execute() {
    if (Prediction.modelName !== 'Prediction') {
      throw new Error('Unexpected Prediction model.');
    }
    throw Object.assign(new Error('PredictionRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
