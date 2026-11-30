import 'package:smartpark/features/device_health/data/datasources/sensor_local_datasource.dart';
import 'package:smartpark/features/device_health/data/datasources/sensor_remote_datasource.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor_reading.dart';
import 'package:smartpark/features/device_health/domain/repositories/sensor_repository.dart';

class SensorRepositoryImpl implements SensorRepository {
  const SensorRepositoryImpl({required this.remote, required this.local});

  final SensorRemoteDataSource remote;
  final SensorLocalDataSource local;

  @override
  Future<List<Sensor>> listSensors(String facilityId) {
    throw UnimplementedError(
      'SensorRepository.listSensors is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<SensorReading>> listReadings(String sensorId) {
    throw UnimplementedError(
      'SensorRepository.listReadings is not implemented in Phase 1.',
    );
  }
}
