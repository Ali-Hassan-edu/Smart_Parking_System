import 'package:smartpark/features/device_health/domain/entities/sensor.dart';
import 'package:smartpark/features/device_health/domain/repositories/sensor_repository.dart';

class ListSensors {
  const ListSensors(this.repository);

  final SensorRepository repository;

  Future<List<Sensor>> call(String facilityId) {
    throw UnimplementedError('ListSensors.call is not implemented in Phase 1.');
  }
}
