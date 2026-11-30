class SensorHeartbeat {
  const SensorHeartbeat({
    required this.id,
    required this.sensorId,
    required this.sequence,
    required this.recordedAt,
  });

  final String id;
  final String sensorId;
  final int sequence;
  final DateTime recordedAt;
}
