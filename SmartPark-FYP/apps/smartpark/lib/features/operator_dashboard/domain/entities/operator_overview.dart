class OperatorOverview {
  const OperatorOverview({
    required this.facilityId,
    required this.pendingArrivals,
    required this.activeSessions,
  });

  final String facilityId;
  final int pendingArrivals;
  final int activeSessions;
}
