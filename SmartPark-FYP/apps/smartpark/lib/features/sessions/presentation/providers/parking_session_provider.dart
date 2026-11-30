import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/sessions/data/datasources/parking_session_local_datasource.dart';
import 'package:smartpark/features/sessions/data/datasources/parking_session_remote_datasource.dart';
import 'package:smartpark/features/sessions/data/repositories/parking_session_repository_impl.dart';
import 'package:smartpark/features/sessions/domain/repositories/parking_session_repository.dart';
import 'package:smartpark/features/sessions/presentation/states/parking_session_state.dart';
import 'package:smartpark/features/sessions/domain/usecases/get_session.dart';
import 'package:smartpark/features/sessions/domain/usecases/list_active_sessions.dart';

final getSessionProvider = Provider<GetSession>((ref) {
  return GetSession(ref.watch(parkingSessionRepositoryProvider));
});

final listActiveSessionsProvider = Provider<ListActiveSessions>((ref) {
  return ListActiveSessions(ref.watch(parkingSessionRepositoryProvider));
});

final parkingSessionRepositoryProvider = Provider<ParkingSessionRepository>((
  ref,
) {
  return ParkingSessionRepositoryImpl(
    remote: ParkingSessionRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingSessionLocalDataSource(),
  );
});

class ParkingSessionController extends Notifier<ParkingSessionState> {
  @override
  ParkingSessionState build() => const ParkingSessionState.initial();

  void markUnavailable() {
    state = const ParkingSessionState(
      errorMessage: 'sessions is not implemented in Phase 1.',
    );
  }
}

final parkingSessionControllerProvider =
    NotifierProvider<ParkingSessionController, ParkingSessionState>(
      ParkingSessionController.new,
    );
