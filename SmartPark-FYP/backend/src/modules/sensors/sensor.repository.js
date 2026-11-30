import { Sensor } from './sensor.model.js';

export class SensorRepository {
  async execute() {
    if (Sensor.modelName !== 'Sensor') {
      throw new Error('Unexpected Sensor model.');
    }
    throw Object.assign(new Error('SensorRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
