import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';

abstract interface class VehicleRepository {
  Future<List<Vehicle>> listVehicles(String userId);
  Future<Vehicle> saveVehicle(Vehicle vehicle);
  Future<Vehicle> updateVehicle(Vehicle vehicle);
  Future<void> deleteVehicle(String vehicleId);
}
