import 'package:smartpark/features/analytics/domain/entities/occupancy_snapshot.dart';

abstract interface class OccupancySnapshotRepository {
  Future<List<OccupancySnapshot>> listSnapshots(String facilityId);
}
