import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/zones/data/datasources/parking_zone_local_datasource.dart';
import 'package:smartpark/features/zones/data/datasources/parking_zone_remote_datasource.dart';
import 'package:smartpark/features/zones/data/repositories/parking_zone_repository_impl.dart';
import 'package:smartpark/features/zones/domain/repositories/parking_zone_repository.dart';
import 'package:smartpark/features/zones/presentation/states/parking_zone_state.dart';
import 'package:smartpark/features/zones/domain/usecases/list_zones.dart';

final listZonesProvider = Provider<ListZones>((ref) {
  return ListZones(ref.watch(parkingZoneRepositoryProvider));
});

final parkingZoneRepositoryProvider = Provider<ParkingZoneRepository>((ref) {
  return ParkingZoneRepositoryImpl(
    remote: ParkingZoneRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingZoneLocalDataSource(),
  );
});

class ParkingZoneController extends Notifier<ParkingZoneState> {
  @override
  ParkingZoneState build() => const ParkingZoneState.initial();

  void markUnavailable() {
    state = const ParkingZoneState(
      errorMessage: 'zones is not implemented in Phase 1.',
    );
  }
}

final parkingZoneControllerProvider =
    NotifierProvider<ParkingZoneController, ParkingZoneState>(
      ParkingZoneController.new,
    );
