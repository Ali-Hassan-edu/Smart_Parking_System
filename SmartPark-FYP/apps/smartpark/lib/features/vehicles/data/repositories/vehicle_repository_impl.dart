import 'package:smartpark/features/vehicles/data/datasources/vehicle_local_datasource.dart';
import 'package:smartpark/features/vehicles/data/datasources/vehicle_remote_datasource.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  const VehicleRepositoryImpl({required this.remote, required this.local});

  final VehicleRemoteDataSource remote;
  final VehicleLocalDataSource local;

  @override
  Future<List<Vehicle>> listVehicles(String userId) async {
    final vehicles = await remote.fetchAll();
    return vehicles.map((item) => item.toEntity()).toList();
  }

  @override
  Future<Vehicle> saveVehicle(Vehicle vehicle) async {
    return (await remote.create(vehicle)).toEntity();
  }

  @override
  Future<Vehicle> updateVehicle(Vehicle vehicle) async {
    return (await remote.update(vehicle)).toEntity();
  }

  @override
  Future<void> deleteVehicle(String vehicleId) {
    return remote.delete(vehicleId);
  }
}
