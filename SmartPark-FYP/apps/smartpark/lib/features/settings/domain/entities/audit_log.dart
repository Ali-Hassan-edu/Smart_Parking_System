class AuditLog {
  const AuditLog({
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
}
