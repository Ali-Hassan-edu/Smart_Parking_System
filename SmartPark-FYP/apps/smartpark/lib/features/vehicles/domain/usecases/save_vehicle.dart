import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/domain/repositories/vehicle_repository.dart';

class SaveVehicle {
  const SaveVehicle(this.repository);

  final VehicleRepository repository;

  Future<Vehicle> call(Vehicle vehicle) {
    return repository.saveVehicle(vehicle);
  }
}
