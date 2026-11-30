import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/history/data/datasources/parking_history_local_datasource.dart';
import 'package:smartpark/features/history/data/datasources/parking_history_remote_datasource.dart';
import 'package:smartpark/features/history/data/repositories/parking_history_repository_impl.dart';
import 'package:smartpark/features/history/domain/repositories/parking_history_repository.dart';
import 'package:smartpark/features/history/presentation/states/parking_history_state.dart';
import 'package:smartpark/features/history/domain/usecases/list_history.dart';

final listHistoryProvider = Provider<ListHistory>((ref) {
  return ListHistory(ref.watch(parkingHistoryRepositoryProvider));
});

final parkingHistoryRepositoryProvider = Provider<ParkingHistoryRepository>((
  ref,
) {
  return ParkingHistoryRepositoryImpl(
    remote: ParkingHistoryRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingHistoryLocalDataSource(),
  );
});

class ParkingHistoryController extends Notifier<ParkingHistoryState> {
  @override
  ParkingHistoryState build() => const ParkingHistoryState.initial();

  void markUnavailable() {
    state = const ParkingHistoryState(
      errorMessage: 'history is not implemented in Phase 1.',
    );
  }
}

final parkingHistoryControllerProvider =
    NotifierProvider<ParkingHistoryController, ParkingHistoryState>(
      ParkingHistoryController.new,
    );
