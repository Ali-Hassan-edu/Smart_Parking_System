import 'package:smartpark/features/analytics/data/models/occupancy_snapshot_model.dart';

class OccupancySnapshotLocalDataSource {
  const OccupancySnapshotLocalDataSource();

  Future<void> cache(List<OccupancySnapshotModel> items) {
    throw UnimplementedError(
      'OccupancySnapshotLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}
