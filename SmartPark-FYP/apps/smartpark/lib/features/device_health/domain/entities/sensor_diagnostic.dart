class SensorDiagnostic {
  const SensorDiagnostic({
    required this.id,
    required this.sensorId,
    required this.summary,
    required this.recordedAt,
  });

  final String id;
  final String sensorId;
  final String summary;
  final DateTime recordedAt;
}
