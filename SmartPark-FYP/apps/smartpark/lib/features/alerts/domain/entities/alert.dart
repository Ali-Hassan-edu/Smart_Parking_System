import 'package:smartpark/core/enums/alert_severity.dart';

class Alert {
  const Alert({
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
}
