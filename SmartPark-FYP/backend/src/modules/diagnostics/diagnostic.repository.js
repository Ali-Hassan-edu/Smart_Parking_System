import { SensorDiagnostic } from './diagnostic.model.js';

export class SensorDiagnosticRepository {
  async execute() {
    if (SensorDiagnostic.modelName !== 'SensorDiagnostic') {
      throw new Error('Unexpected SensorDiagnostic model.');
    }
    throw Object.assign(new Error('SensorDiagnosticRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
