import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor_heartbeat.dart';

class SensorHeartbeatModel {
  const SensorHeartbeatModel({
    required this.id,
    required this.sensorId,
    required this.sequence,
    required this.recordedAt,
  });

  final String id;
  final String sensorId;
  final int sequence;
  final DateTime recordedAt;

  factory SensorHeartbeatModel.fromJson(Map<String, dynamic> json) {
    return SensorHeartbeatModel(
      id: Json.string(json, 'id'),
      sensorId: Json.string(json, 'sensorId'),
      sequence: Json.integer(json, 'sequence'),
      recordedAt: Json.utc(json, 'recordedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sensorId': sensorId,
    'sequence': sequence,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
  };

  SensorHeartbeat toEntity() {
    return SensorHeartbeat(
      id: id,
      sensorId: sensorId,
      sequence: sequence,
      recordedAt: recordedAt,
    );
  }
}
