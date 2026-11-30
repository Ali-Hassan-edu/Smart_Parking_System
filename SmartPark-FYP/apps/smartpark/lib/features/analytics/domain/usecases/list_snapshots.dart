import 'package:smartpark/features/analytics/domain/entities/occupancy_snapshot.dart';
import 'package:smartpark/features/analytics/domain/repositories/occupancy_snapshot_repository.dart';

class ListSnapshots {
  const ListSnapshots(this.repository);

  final OccupancySnapshotRepository repository;

  Future<List<OccupancySnapshot>> call(String facilityId) {
    throw UnimplementedError(
      'ListSnapshots.call is not implemented in Phase 1.',
    );
  }
}
