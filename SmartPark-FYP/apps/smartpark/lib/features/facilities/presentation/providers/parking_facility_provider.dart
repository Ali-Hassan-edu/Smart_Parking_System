import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/data/datasources/parking_facility_local_datasource.dart';
import 'package:smartpark/features/facilities/data/datasources/parking_facility_remote_datasource.dart';
import 'package:smartpark/features/facilities/data/repositories/parking_facility_repository_impl.dart';
import 'package:smartpark/features/facilities/domain/repositories/parking_facility_repository.dart';
import 'package:smartpark/features/facilities/presentation/states/parking_facility_state.dart';
import 'package:smartpark/features/facilities/domain/usecases/list_facilities.dart';
import 'package:smartpark/features/facilities/domain/usecases/get_facility.dart';

final listFacilitiesProvider = Provider<ListFacilities>((ref) {
  return ListFacilities(ref.watch(parkingFacilityRepositoryProvider));
});

final getFacilityProvider = Provider<GetFacility>((ref) {
  return GetFacility(ref.watch(parkingFacilityRepositoryProvider));
});

final parkingFacilityRepositoryProvider = Provider<ParkingFacilityRepository>((
  ref,
) {
  return ParkingFacilityRepositoryImpl(
    remote: ParkingFacilityRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingFacilityLocalDataSource(),
  );
});

class ParkingFacilityController extends Notifier<ParkingFacilityState> {
  @override
  ParkingFacilityState build() => const ParkingFacilityState.initial();

  void markUnavailable() {
    state = const ParkingFacilityState(
      errorMessage: 'facilities is not implemented in Phase 1.',
    );
  }
}

final facilitiesProvider = FutureProvider<List<ParkingFacility>>((ref) async {
  final auth = ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  if (!auth.signedIn) {
    return [];
  }
  return ref.watch(listFacilitiesProvider).call();
});

final parkingFacilityControllerProvider =
    NotifierProvider<ParkingFacilityController, ParkingFacilityState>(
      ParkingFacilityController.new,
    );
