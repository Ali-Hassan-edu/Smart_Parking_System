import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor.dart';

class SensorModel {
  const SensorModel({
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

  factory SensorModel.fromJson(Map<String, dynamic> json) {
    return SensorModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      slotId: Json.string(json, 'slotId'),
      code: Json.string(json, 'code'),
      health: Json.enumeration(SensorHealthStatus.values, json, 'health'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'slotId': slotId,
    'code': code,
    'health': health.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Sensor toEntity() {
    return Sensor(
      id: id,
      facilityId: facilityId,
      slotId: slotId,
      code: code,
      health: health,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
