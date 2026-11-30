import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';

class BookingModel {
  const BookingModel({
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

  factory BookingModel.fromApi(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse('${json['createdAt']}')?.toUtc() ??
        DateTime.now().toUtc();
    return BookingModel(
      id: '${json['id']}',
      userId: '${json['userId']}',
      vehicleId: '${json['vehicleId']}',
      facilityId: '${json['facilityId']}',
      slotId: '${json['slotId']}',
      status: _bookingStatus('${json['status']}'),
      scheduledStart: DateTime.parse('${json['scheduledArrivalAt']}').toUtc(),
      scheduledEnd: DateTime.parse('${json['scheduledDepartureAt']}').toUtc(),
      createdAt: created,
      updatedAt: DateTime.tryParse('${json['updatedAt']}')?.toUtc() ?? created,
    );
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      vehicleId: Json.string(json, 'vehicleId'),
      facilityId: Json.string(json, 'facilityId'),
      slotId: Json.string(json, 'slotId'),
      status: Json.enumeration(BookingStatus.values, json, 'status'),
      scheduledStart: Json.utc(json, 'scheduledStart'),
      scheduledEnd: Json.utc(json, 'scheduledEnd'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'vehicleId': vehicleId,
    'facilityId': facilityId,
    'slotId': slotId,
    'status': status.name,
    'scheduledStart': scheduledStart.toUtc().toIso8601String(),
    'scheduledEnd': scheduledEnd.toUtc().toIso8601String(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Booking toEntity() {
    return Booking(
      id: id,
      userId: userId,
      vehicleId: vehicleId,
      facilityId: facilityId,
      slotId: slotId,
      status: status,
      scheduledStart: scheduledStart,
      scheduledEnd: scheduledEnd,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

BookingStatus _bookingStatus(String value) {
  switch (value) {
    case 'checked_in':
      return BookingStatus.checkedIn;
    case 'no_show':
      return BookingStatus.noShow;
    default:
      return BookingStatus.values.byName(value);
  }
}
