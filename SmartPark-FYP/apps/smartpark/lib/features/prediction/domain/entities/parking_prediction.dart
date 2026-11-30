class ParkingPrediction {
  const ParkingPrediction({
    required this.id,
    required this.facilityId,
    required this.weekday,
    required this.hour,
    required this.predictedOccupancyBasisPoints,
    required this.generatedAt,
  });

  final String id;
  final String facilityId;
  final int weekday;
  final int hour;
  final int predictedOccupancyBasisPoints;
  final DateTime generatedAt;
}
