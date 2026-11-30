import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/vehicles/data/models/vehicle_model.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';

class VehicleRemoteDataSource {
  const VehicleRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<VehicleModel>> fetchAll() async {
    final data = await client.requestData('GET', '/api/vehicles');
    return (data as List)
        .map(
          (item) =>
              VehicleModel.fromApi(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<VehicleModel> create(Vehicle vehicle) async {
    final data = await client.requestData(
      'POST',
      '/api/vehicles',
      body: _body(vehicle),
    );
    return VehicleModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<VehicleModel> update(Vehicle vehicle) async {
    final data = await client.requestData(
      'PATCH',
      '/api/vehicles/${vehicle.id}',
      body: _body(vehicle, isDefault: vehicle.isDefault),
    );
    return VehicleModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<void> delete(String vehicleId) async {
    await client.requestData('DELETE', '/api/vehicles/$vehicleId');
  }

  Map<String, Object> _body(Vehicle vehicle, {bool isDefault = false}) {
    return {
      'registrationNumber': vehicle.plateNumber,
      'type': vehicle.type.name,
      'make': vehicle.make,
      'model': vehicle.modelName,
      'color': vehicle.color,
      'isDefault': isDefault || vehicle.isDefault,
    };
  }
}
