import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/analytics/data/models/occupancy_snapshot_model.dart';

class OccupancySnapshotRemoteDataSource {
  const OccupancySnapshotRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<OccupancySnapshotModel>> fetchAll() {
    throw UnimplementedError(
      'OccupancySnapshotRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
