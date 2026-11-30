import 'package:smartpark/core/enums/session_status.dart';

class ParkingSession {
  const ParkingSession({
    required this.id,
    this.bookingId,
    required this.vehicleId,
    required this.slotId,
    required this.facilityId,
    required this.status,
    this.entryAt,
    this.exitAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? bookingId;
  final String vehicleId;
  final String slotId;
  final String facilityId;
  final SessionStatus status;
  final DateTime? entryAt;
  final DateTime? exitAt;
  final DateTime createdAt;
  final DateTime updatedAt;
}
