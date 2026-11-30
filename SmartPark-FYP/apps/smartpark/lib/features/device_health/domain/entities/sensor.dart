import 'package:smartpark/core/enums/sensor_health_status.dart';

class Sensor {
  const Sensor({
    required this.id,
    required this.facilityId,
    required this.slotId,
    required this.code,
    required this.health,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String slotId;
  final String code;
  final SensorHealthStatus health;
  final DateTime createdAt;
  final DateTime updatedAt;
}
