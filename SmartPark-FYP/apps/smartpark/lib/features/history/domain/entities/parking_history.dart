import 'package:smartpark/core/utils/money.dart';

class ParkingHistory {
  const ParkingHistory({
    required this.id,
    required this.userId,
    required this.sessionId,
    required this.facilityName,
    required this.slotCode,
    required this.startedAt,
    required this.endedAt,
    required this.total,
  });

  final String id;
  final String userId;
  final String sessionId;
  final String facilityName;
  final String slotCode;
  final DateTime startedAt;
  final DateTime endedAt;
  final Money total;
}
