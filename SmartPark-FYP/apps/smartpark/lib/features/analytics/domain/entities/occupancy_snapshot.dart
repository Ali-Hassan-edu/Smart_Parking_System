class OccupancySnapshot {
  const OccupancySnapshot({
    required this.id,
    required this.facilityId,
    required this.capturedAt,
    required this.occupiedSlots,
    required this.totalSlots,
  });

  final String id;
  final String facilityId;
  final DateTime capturedAt;
  final int occupiedSlots;
  final int totalSlots;
}
