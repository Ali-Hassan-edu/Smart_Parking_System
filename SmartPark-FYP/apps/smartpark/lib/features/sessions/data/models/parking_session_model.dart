import 'package:smartpark/core/enums/session_status.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/sessions/domain/entities/parking_session.dart';

class ParkingSessionModel {
  const ParkingSessionModel({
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

  factory ParkingSessionModel.fromJson(Map<String, dynamic> json) {
    return ParkingSessionModel(
      id: Json.string(json, 'id'),
      bookingId: Json.optionalString(json, 'bookingId'),
      vehicleId: Json.string(json, 'vehicleId'),
      slotId: Json.string(json, 'slotId'),
      facilityId: Json.string(json, 'facilityId'),
      status: Json.enumeration(SessionStatus.values, json, 'status'),
      entryAt: Json.optionalUtc(json, 'entryAt'),
      exitAt: Json.optionalUtc(json, 'exitAt'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookingId': bookingId,
    'vehicleId': vehicleId,
    'slotId': slotId,
    'facilityId': facilityId,
    'status': status.name,
    'entryAt': entryAt?.toUtc().toIso8601String(),
    'exitAt': exitAt?.toUtc().toIso8601String(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  ParkingSession toEntity() {
    return ParkingSession(
      id: id,
      bookingId: bookingId,
      vehicleId: vehicleId,
      slotId: slotId,
      facilityId: facilityId,
      status: status,
      entryAt: entryAt,
      exitAt: exitAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
