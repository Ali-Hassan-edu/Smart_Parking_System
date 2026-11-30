import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/device_health/domain/entities/sensor_diagnostic.dart';

class SensorDiagnosticModel {
  const SensorDiagnosticModel({
    required this.id,
    required this.sensorId,
    required this.summary,
    required this.recordedAt,
  });

  final String id;
  final String sensorId;
  final String summary;
  final DateTime recordedAt;

  factory SensorDiagnosticModel.fromJson(Map<String, dynamic> json) {
    return SensorDiagnosticModel(
      id: Json.string(json, 'id'),
      sensorId: Json.string(json, 'sensorId'),
      summary: Json.string(json, 'summary'),
      recordedAt: Json.utc(json, 'recordedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sensorId': sensorId,
    'summary': summary,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
  };

  SensorDiagnostic toEntity() {
    return SensorDiagnostic(
      id: id,
      sensorId: sensorId,
      summary: summary,
      recordedAt: recordedAt,
    );
  }
}
