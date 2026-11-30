class SensorReading {
  const SensorReading({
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
}
