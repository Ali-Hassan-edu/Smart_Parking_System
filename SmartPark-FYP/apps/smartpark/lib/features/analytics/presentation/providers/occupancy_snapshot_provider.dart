import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/analytics/data/datasources/occupancy_snapshot_local_datasource.dart';
import 'package:smartpark/features/analytics/data/datasources/occupancy_snapshot_remote_datasource.dart';
import 'package:smartpark/features/analytics/data/repositories/occupancy_snapshot_repository_impl.dart';
import 'package:smartpark/features/analytics/domain/repositories/occupancy_snapshot_repository.dart';
import 'package:smartpark/features/analytics/presentation/states/occupancy_snapshot_state.dart';
import 'package:smartpark/features/analytics/domain/usecases/list_snapshots.dart';

final listSnapshotsProvider = Provider<ListSnapshots>((ref) {
  return ListSnapshots(ref.watch(occupancySnapshotRepositoryProvider));
});

final occupancySnapshotRepositoryProvider =
    Provider<OccupancySnapshotRepository>((ref) {
      return OccupancySnapshotRepositoryImpl(
        remote: OccupancySnapshotRemoteDataSource(ref.watch(apiClientProvider)),
        local: const OccupancySnapshotLocalDataSource(),
      );
    });

class OccupancySnapshotController extends Notifier<OccupancySnapshotState> {
  @override
  OccupancySnapshotState build() => const OccupancySnapshotState.initial();

  void markUnavailable() {
    state = const OccupancySnapshotState(
      errorMessage: 'analytics is not implemented in Phase 1.',
    );
  }
}

final occupancySnapshotControllerProvider =
    NotifierProvider<OccupancySnapshotController, OccupancySnapshotState>(
      OccupancySnapshotController.new,
    );
