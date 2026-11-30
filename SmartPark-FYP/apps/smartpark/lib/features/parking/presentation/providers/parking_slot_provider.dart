import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/data/datasources/parking_slot_local_datasource.dart';
import 'package:smartpark/features/parking/data/datasources/parking_slot_remote_datasource.dart';
import 'package:smartpark/features/parking/data/repositories/parking_slot_repository_impl.dart';
import 'package:smartpark/features/parking/domain/repositories/parking_slot_repository.dart';
import 'package:smartpark/features/parking/presentation/states/parking_slot_state.dart';
import 'package:smartpark/features/parking/domain/usecases/list_slots.dart';
import 'package:smartpark/features/parking/domain/usecases/get_slot.dart';

final listSlotsProvider = Provider<ListSlots>((ref) {
  return ListSlots(ref.watch(parkingSlotRepositoryProvider));
});

final getSlotProvider = Provider<GetSlot>((ref) {
  return GetSlot(ref.watch(parkingSlotRepositoryProvider));
});

final parkingSlotRepositoryProvider = Provider<ParkingSlotRepository>((ref) {
  return ParkingSlotRepositoryImpl(
    remote: ParkingSlotRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingSlotLocalDataSource(),
  );
});

class ParkingSlotController extends Notifier<ParkingSlotState> {
  @override
  ParkingSlotState build() => const ParkingSlotState.initial();

  void markUnavailable() {
    state = const ParkingSlotState(
      errorMessage: 'parking is not implemented in Phase 1.',
    );
  }
}

final facilitySlotsProvider = FutureProvider.family<List<ParkingSlot>, String>((
  ref,
  facilityId,
) async {
  final auth = ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  if (!auth.signedIn || facilityId.isEmpty) {
    return [];
  }
  return ref.watch(listSlotsProvider).call(facilityId);
});

final parkingSlotControllerProvider =
    NotifierProvider<ParkingSlotController, ParkingSlotState>(
      ParkingSlotController.new,
    );
