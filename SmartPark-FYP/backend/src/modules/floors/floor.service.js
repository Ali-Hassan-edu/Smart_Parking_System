import { FloorRepository } from './floor.repository.js';

export class FloorService {
  constructor(repository = new FloorRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('FloorService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
