import 'package:smartpark/features/device_health/domain/entities/sensor.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor_reading.dart';

abstract interface class SensorRepository {
  Future<List<Sensor>> listSensors(String facilityId);
  Future<List<SensorReading>> listReadings(String sensorId);
}
