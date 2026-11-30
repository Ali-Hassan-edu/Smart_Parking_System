import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/floors/data/models/parking_floor_model.dart';

class ParkingFloorRemoteDataSource {
  const ParkingFloorRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingFloorModel>> fetchAll() {
    throw UnimplementedError(
      'ParkingFloorRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
