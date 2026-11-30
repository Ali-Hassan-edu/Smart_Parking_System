import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/zones/data/models/parking_zone_model.dart';

class ParkingZoneRemoteDataSource {
  const ParkingZoneRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingZoneModel>> fetchAll() {
    throw UnimplementedError(
      'ParkingZoneRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
