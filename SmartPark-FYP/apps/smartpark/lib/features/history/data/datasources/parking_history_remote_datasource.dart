import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/history/data/models/parking_history_model.dart';

class ParkingHistoryRemoteDataSource {
  const ParkingHistoryRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingHistoryModel>> fetchAll() {
    throw UnimplementedError(
      'ParkingHistoryRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
