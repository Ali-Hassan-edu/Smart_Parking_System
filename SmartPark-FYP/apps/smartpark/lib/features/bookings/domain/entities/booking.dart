import 'package:smartpark/core/enums/booking_status.dart';

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.vehicleId,
    required this.facilityId,
    required this.slotId,
    required this.status,
    required this.scheduledStart,
    required this.scheduledEnd,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String vehicleId;
  final String facilityId;
  final String slotId;
  final BookingStatus status;
  final DateTime scheduledStart;
  final DateTime scheduledEnd;
  final DateTime createdAt;
  final DateTime updatedAt;
}
