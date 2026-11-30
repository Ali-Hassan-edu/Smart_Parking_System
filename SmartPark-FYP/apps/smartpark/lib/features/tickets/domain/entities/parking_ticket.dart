class ParkingTicket {
  const ParkingTicket({
    required this.id,
    required this.bookingId,
    required this.code,
    required this.issuedAt,
    required this.expiresAt,
    this.usedAt,
  });

  final String id;
  final String bookingId;
  final String code;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final DateTime? usedAt;
}
