import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';

final parkingLifecycleApiProvider = Provider<ParkingLifecycleApi>((ref) {
  return const ParkingLifecycleApi();
});

final activeParkingSessionProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
      ref.watch(authSessionControllerProvider);
      ref.watch(liveRevisionProvider);
      return ref.watch(parkingLifecycleApiProvider).activeSession();
    });

final parkingHistoryItemsProvider =
    FutureProvider<List<Map<String, dynamic>>>((ref) async {
      ref.watch(authSessionControllerProvider);
      ref.watch(liveRevisionProvider);
      return ref.watch(parkingLifecycleApiProvider).history();
    });
