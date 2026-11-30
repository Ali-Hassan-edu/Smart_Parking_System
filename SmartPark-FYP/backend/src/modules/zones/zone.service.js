import { ZoneRepository } from './zone.repository.js';

export class ZoneService {
  constructor(repository = new ZoneRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('ZoneService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
