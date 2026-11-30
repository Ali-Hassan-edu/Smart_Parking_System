import { Alert } from './alert.model.js';

export class AlertRepository {
  async execute() {
    if (Alert.modelName !== 'Alert') {
      throw new Error('Unexpected Alert model.');
    }
    throw Object.assign(new Error('AlertRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
