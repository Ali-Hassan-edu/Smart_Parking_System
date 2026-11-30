import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/data/datasources/vehicle_local_datasource.dart';
import 'package:smartpark/features/vehicles/data/datasources/vehicle_remote_datasource.dart';
import 'package:smartpark/features/vehicles/data/repositories/vehicle_repository_impl.dart';
import 'package:smartpark/features/vehicles/domain/repositories/vehicle_repository.dart';
import 'package:smartpark/features/vehicles/presentation/states/vehicle_state.dart';
import 'package:smartpark/features/vehicles/domain/usecases/list_vehicles.dart';
import 'package:smartpark/features/vehicles/domain/usecases/save_vehicle.dart';

final listVehiclesProvider = Provider<ListVehicles>((ref) {
  return ListVehicles(ref.watch(vehicleRepositoryProvider));
});

final saveVehicleProvider = Provider<SaveVehicle>((ref) {
  return SaveVehicle(ref.watch(vehicleRepositoryProvider));
});

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepositoryImpl(
    remote: VehicleRemoteDataSource(ref.watch(apiClientProvider)),
    local: const VehicleLocalDataSource(),
  );
});

class VehicleController extends Notifier<VehicleState> {
  @override
  VehicleState build() => const VehicleState.initial();

  void markUnavailable() {
    state = const VehicleState(
      errorMessage: 'vehicles is not implemented in Phase 1.',
    );
  }
}

final myVehiclesProvider = FutureProvider<List<Vehicle>>((ref) async {
  final auth = ref.watch(authSessionControllerProvider);
  if (!auth.signedIn) {
    return [];
  }
  return ref.watch(listVehiclesProvider).call(auth.session!.userId);
});

final vehicleControllerProvider =
    NotifierProvider<VehicleController, VehicleState>(VehicleController.new);
