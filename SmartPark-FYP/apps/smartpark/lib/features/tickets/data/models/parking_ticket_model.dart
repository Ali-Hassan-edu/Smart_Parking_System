import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/tickets/domain/entities/parking_ticket.dart';

class ParkingTicketModel {
  const ParkingTicketModel({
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

  factory ParkingTicketModel.fromApi(Map<String, dynamic> json) {
    return ParkingTicketModel(
      id: '${json['bookingId']}',
      bookingId: '${json['bookingId']}',
      code: '${json['token']}',
      issuedAt: DateTime.parse('${json['arrivalAt']}').toUtc(),
      expiresAt: DateTime.parse('${json['expiresAt']}').toUtc(),
    );
  }

  factory ParkingTicketModel.fromJson(Map<String, dynamic> json) {
    return ParkingTicketModel(
      id: Json.string(json, 'id'),
      bookingId: Json.string(json, 'bookingId'),
      code: Json.string(json, 'code'),
      issuedAt: Json.utc(json, 'issuedAt'),
      expiresAt: Json.utc(json, 'expiresAt'),
      usedAt: Json.optionalUtc(json, 'usedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookingId': bookingId,
    'code': code,
    'issuedAt': issuedAt.toUtc().toIso8601String(),
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'usedAt': usedAt?.toUtc().toIso8601String(),
  };

  ParkingTicket toEntity() {
    return ParkingTicket(
      id: id,
      bookingId: bookingId,
      code: code,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      usedAt: usedAt,
    );
  }
}
