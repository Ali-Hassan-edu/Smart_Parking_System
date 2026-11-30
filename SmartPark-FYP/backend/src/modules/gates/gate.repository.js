import { Gate } from './gate.model.js';

export class GateRepository {
  async execute() {
    if (Gate.modelName !== 'Gate') {
      throw new Error('Unexpected Gate model.');
    }
    throw Object.assign(new Error('GateRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
