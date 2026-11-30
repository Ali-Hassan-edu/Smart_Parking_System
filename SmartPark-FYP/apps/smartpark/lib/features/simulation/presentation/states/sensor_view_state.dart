import 'package:smartpark/core/enums/sensor_health_status.dart';

class SensorViewState {
  const SensorViewState({this.health = SensorHealthStatus.healthy});

  final SensorHealthStatus health;
}
