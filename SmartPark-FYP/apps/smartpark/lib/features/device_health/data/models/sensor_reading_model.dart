import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor_reading.dart';

class SensorReadingModel {
  const SensorReadingModel({
    required this.id,
    required this.sensorId,
    required this.occupied,
    required this.sequence,
    required this.recordedAt,
  });

  final String id;
  final String sensorId;
  final bool occupied;
  final int sequence;
  final DateTime recordedAt;

  factory SensorReadingModel.fromJson(Map<String, dynamic> json) {
    return SensorReadingModel(
      id: Json.string(json, 'id'),
      sensorId: Json.string(json, 'sensorId'),
      occupied: Json.boolean(json, 'occupied'),
      sequence: Json.integer(json, 'sequence'),
      recordedAt: Json.utc(json, 'recordedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sensorId': sensorId,
    'occupied': occupied,
    'sequence': sequence,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
  };

  SensorReading toEntity() {
    return SensorReading(
      id: id,
      sensorId: sensorId,
      occupied: occupied,
      sequence: sequence,
      recordedAt: recordedAt,
    );
  }
}
