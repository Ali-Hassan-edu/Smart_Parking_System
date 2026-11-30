import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/settings/domain/entities/audit_log.dart';

class AuditLogModel {
  const AuditLogModel({
    required this.id,
    required this.actorId,
    required this.action,
    required this.targetType,
    required this.targetId,
    required this.occurredAt,
  });

  final String id;
  final String actorId;
  final String action;
  final String targetType;
  final String targetId;
  final DateTime occurredAt;

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: Json.string(json, 'id'),
      actorId: Json.string(json, 'actorId'),
      action: Json.string(json, 'action'),
      targetType: Json.string(json, 'targetType'),
      targetId: Json.string(json, 'targetId'),
      occurredAt: Json.utc(json, 'occurredAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'actorId': actorId,
    'action': action,
    'targetType': targetType,
    'targetId': targetId,
    'occurredAt': occurredAt.toUtc().toIso8601String(),
  };

  AuditLog toEntity() {
    return AuditLog(
      id: id,
      actorId: actorId,
      action: action,
      targetType: targetType,
      targetId: targetId,
      occurredAt: occurredAt,
    );
  }
}
