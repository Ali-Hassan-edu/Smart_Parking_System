import 'package:smartpark/features/analytics/data/datasources/occupancy_snapshot_local_datasource.dart';
import 'package:smartpark/features/analytics/data/datasources/occupancy_snapshot_remote_datasource.dart';
import 'package:smartpark/features/analytics/domain/entities/occupancy_snapshot.dart';
import 'package:smartpark/features/analytics/domain/repositories/occupancy_snapshot_repository.dart';

class OccupancySnapshotRepositoryImpl implements OccupancySnapshotRepository {
  const OccupancySnapshotRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final OccupancySnapshotRemoteDataSource remote;
  final OccupancySnapshotLocalDataSource local;

  @override
  Future<List<OccupancySnapshot>> listSnapshots(String facilityId) {
    throw UnimplementedError(
      'OccupancySnapshotRepository.listSnapshots is not implemented in Phase 1.',
    );
  }
}
