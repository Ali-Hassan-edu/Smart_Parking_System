import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/sessions/data/models/parking_session_model.dart';

class ParkingSessionRemoteDataSource {
  const ParkingSessionRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingSessionModel>> fetchAll() {
    throw UnimplementedError(
      'ParkingSessionRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
