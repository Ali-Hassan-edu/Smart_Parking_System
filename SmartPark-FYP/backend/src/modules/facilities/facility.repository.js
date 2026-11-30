import { Facility } from './facility.model.js';

export class FacilityRepository {
  async execute() {
    if (Facility.modelName !== 'Facility') {
      throw new Error('Unexpected Facility model.');
    }
    throw Object.assign(new Error('FacilityRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
