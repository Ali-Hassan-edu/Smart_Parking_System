import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/floors/data/datasources/parking_floor_local_datasource.dart';
import 'package:smartpark/features/floors/data/datasources/parking_floor_remote_datasource.dart';
import 'package:smartpark/features/floors/data/repositories/parking_floor_repository_impl.dart';
import 'package:smartpark/features/floors/domain/repositories/parking_floor_repository.dart';
import 'package:smartpark/features/floors/presentation/states/parking_floor_state.dart';
import 'package:smartpark/features/floors/domain/usecases/list_floors.dart';

final listFloorsProvider = Provider<ListFloors>((ref) {
  return ListFloors(ref.watch(parkingFloorRepositoryProvider));
});

final parkingFloorRepositoryProvider = Provider<ParkingFloorRepository>((ref) {
  return ParkingFloorRepositoryImpl(
    remote: ParkingFloorRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ParkingFloorLocalDataSource(),
  );
});

class ParkingFloorController extends Notifier<ParkingFloorState> {
  @override
  ParkingFloorState build() => const ParkingFloorState.initial();

  void markUnavailable() {
    state = const ParkingFloorState(
      errorMessage: 'floors is not implemented in Phase 1.',
    );
  }
}

final parkingFloorControllerProvider =
    NotifierProvider<ParkingFloorController, ParkingFloorState>(
      ParkingFloorController.new,
    );
