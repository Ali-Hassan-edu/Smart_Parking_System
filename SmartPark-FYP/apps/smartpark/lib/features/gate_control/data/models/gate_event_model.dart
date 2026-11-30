import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/gate_control/domain/entities/gate_event.dart';

class GateEventModel {
  const GateEventModel({
    required this.id,
    required this.gateId,
    this.sessionId,
    required this.eventType,
    required this.authorized,
    required this.occurredAt,
  });

  final String id;
  final String gateId;
  final String? sessionId;
  final String eventType;
  final bool authorized;
  final DateTime occurredAt;

  factory GateEventModel.fromJson(Map<String, dynamic> json) {
    return GateEventModel(
      id: Json.string(json, 'id'),
      gateId: Json.string(json, 'gateId'),
      sessionId: Json.optionalString(json, 'sessionId'),
      eventType: Json.string(json, 'eventType'),
      authorized: Json.boolean(json, 'authorized'),
      occurredAt: Json.utc(json, 'occurredAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'gateId': gateId,
    'sessionId': sessionId,
    'eventType': eventType,
    'authorized': authorized,
    'occurredAt': occurredAt.toUtc().toIso8601String(),
  };

  GateEvent toEntity() {
    return GateEvent(
      id: id,
      gateId: gateId,
      sessionId: sessionId,
      eventType: eventType,
      authorized: authorized,
      occurredAt: occurredAt,
    );
  }
}
