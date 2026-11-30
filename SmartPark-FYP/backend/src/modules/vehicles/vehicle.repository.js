import { Vehicle } from './vehicle.model.js';

export class VehicleRepository {
  async execute() {
    if (Vehicle.modelName !== 'Vehicle') {
      throw new Error('Unexpected Vehicle model.');
    }
    throw Object.assign(new Error('VehicleRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
