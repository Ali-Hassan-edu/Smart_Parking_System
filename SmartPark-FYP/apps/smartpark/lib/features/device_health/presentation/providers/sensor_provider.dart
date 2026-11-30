import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/device_health/data/datasources/sensor_local_datasource.dart';
import 'package:smartpark/features/device_health/data/datasources/sensor_remote_datasource.dart';
import 'package:smartpark/features/device_health/data/repositories/sensor_repository_impl.dart';
import 'package:smartpark/features/device_health/domain/repositories/sensor_repository.dart';
import 'package:smartpark/features/device_health/presentation/states/sensor_state.dart';
import 'package:smartpark/features/device_health/domain/usecases/list_sensors.dart';

final listSensorsProvider = Provider<ListSensors>((ref) {
  return ListSensors(ref.watch(sensorRepositoryProvider));
});

final sensorRepositoryProvider = Provider<SensorRepository>((ref) {
  return SensorRepositoryImpl(
    remote: SensorRemoteDataSource(ref.watch(apiClientProvider)),
    local: const SensorLocalDataSource(),
  );
});

class SensorController extends Notifier<SensorState> {
  @override
  SensorState build() => const SensorState.initial();

  void markUnavailable() {
    state = const SensorState(
      errorMessage: 'device_health is not implemented in Phase 1.',
    );
  }
}

final sensorControllerProvider =
    NotifierProvider<SensorController, SensorState>(SensorController.new);
