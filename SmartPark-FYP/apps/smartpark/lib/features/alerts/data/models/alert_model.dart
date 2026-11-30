import 'package:smartpark/core/enums/alert_severity.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/alerts/domain/entities/alert.dart';

class AlertModel {
  const AlertModel({
    required this.id,
    required this.facilityId,
    this.sensorId,
    required this.severity,
    required this.title,
    required this.message,
    required this.createdAt,
    this.acknowledgedAt,
  });

  final String id;
  final String facilityId;
  final String? sensorId;
  final AlertSeverity severity;
  final String title;
  final String message;
  final DateTime createdAt;
  final DateTime? acknowledgedAt;

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      sensorId: Json.optionalString(json, 'sensorId'),
      severity: Json.enumeration(AlertSeverity.values, json, 'severity'),
      title: Json.string(json, 'title'),
      message: Json.string(json, 'message'),
      createdAt: Json.utc(json, 'createdAt'),
      acknowledgedAt: Json.optionalUtc(json, 'acknowledgedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'sensorId': sensorId,
    'severity': severity.name,
    'title': title,
    'message': message,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'acknowledgedAt': acknowledgedAt?.toUtc().toIso8601String(),
  };

  Alert toEntity() {
    return Alert(
      id: id,
      facilityId: facilityId,
      sensorId: sensorId,
      severity: severity,
      title: title,
      message: message,
      createdAt: createdAt,
      acknowledgedAt: acknowledgedAt,
    );
  }
}
