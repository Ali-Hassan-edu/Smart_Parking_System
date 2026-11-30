import 'package:smartpark/core/enums/sensor_health_status.dart';

class VirtualSensor {
  const VirtualSensor({
    required this.id,
    required this.bayCode,
    required this.health,
    required this.occupied,
  });

  final String id;
  final String bayCode;
  final SensorHealthStatus health;
  final bool occupied;
}
