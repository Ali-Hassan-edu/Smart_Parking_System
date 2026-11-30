import { Zone } from './zone.model.js';

export class ZoneRepository {
  async execute() {
    if (Zone.modelName !== 'Zone') {
      throw new Error('Unexpected Zone model.');
    }
    throw Object.assign(new Error('ZoneRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
