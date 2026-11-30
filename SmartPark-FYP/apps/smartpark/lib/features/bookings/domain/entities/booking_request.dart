class BookingRequest {
  const BookingRequest({
    required this.facilityId,
    required this.slotId,
    required this.vehicleId,
    required this.scheduledStart,
    required this.scheduledEnd,
  });

  final String facilityId;
  final String slotId;
  final String vehicleId;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
}
