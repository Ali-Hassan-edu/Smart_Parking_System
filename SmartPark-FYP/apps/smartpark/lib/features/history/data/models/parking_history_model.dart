import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/history/domain/entities/parking_history.dart';

class ParkingHistoryModel {
  const ParkingHistoryModel({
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

  factory ParkingHistoryModel.fromJson(Map<String, dynamic> json) {
    return ParkingHistoryModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      sessionId: Json.string(json, 'sessionId'),
      facilityName: Json.string(json, 'facilityName'),
      slotCode: Json.string(json, 'slotCode'),
      startedAt: Json.utc(json, 'startedAt'),
      endedAt: Json.utc(json, 'endedAt'),
      total: Json.money(json, 'total'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'sessionId': sessionId,
    'facilityName': facilityName,
    'slotCode': slotCode,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'endedAt': endedAt.toUtc().toIso8601String(),
    'total': total.toJson(),
  };

  ParkingHistory toEntity() {
    return ParkingHistory(
      id: id,
      userId: userId,
      sessionId: sessionId,
      facilityName: facilityName,
      slotCode: slotCode,
      startedAt: startedAt,
      endedAt: endedAt,
      total: total,
    );
  }
}
