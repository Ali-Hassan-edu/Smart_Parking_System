import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';

class BookingRequestModel {
  const BookingRequestModel({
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

  factory BookingRequestModel.fromJson(Map<String, dynamic> json) {
    return BookingRequestModel(
      facilityId: Json.string(json, 'facilityId'),
      slotId: Json.string(json, 'slotId'),
      vehicleId: Json.string(json, 'vehicleId'),
      scheduledStart: Json.utc(json, 'scheduledStart'),
      scheduledEnd: Json.utc(json, 'scheduledEnd'),
    );
  }

  Map<String, dynamic> toJson() => {
    'facilityId': facilityId,
    'slotId': slotId,
    'vehicleId': vehicleId,
    'scheduledStart': scheduledStart.toUtc().toIso8601String(),
    'scheduledEnd': scheduledEnd.toUtc().toIso8601String(),
  };

  BookingRequest toEntity() {
    return BookingRequest(
      facilityId: facilityId,
      slotId: slotId,
      vehicleId: vehicleId,
      scheduledStart: scheduledStart,
      scheduledEnd: scheduledEnd,
    );
  }
}
