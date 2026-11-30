import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/domain/repositories/vehicle_repository.dart';

class ListVehicles {
  const ListVehicles(this.repository);

  final VehicleRepository repository;

  Future<List<Vehicle>> call(String userId) {
    return repository.listVehicles(userId);
  }
}
