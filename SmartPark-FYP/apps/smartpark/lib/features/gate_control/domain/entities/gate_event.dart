class GateEvent {
  const GateEvent({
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
}
