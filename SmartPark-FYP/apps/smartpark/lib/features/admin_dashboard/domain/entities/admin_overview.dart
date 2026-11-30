class AdminOverview {
  const AdminOverview({
    required this.facilityId,
    required this.availableSlots,
    required this.occupiedSlots,
    required this.activeSessions,
  });

  final String facilityId;
  final int availableSlots;
  final int occupiedSlots;
  final int activeSessions;
}
