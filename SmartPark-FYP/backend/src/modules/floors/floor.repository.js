import { Floor } from './floor.model.js';

export class FloorRepository {
  async execute() {
    if (Floor.modelName !== 'Floor') {
      throw new Error('Unexpected Floor model.');
    }
    throw Object.assign(new Error('FloorRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
