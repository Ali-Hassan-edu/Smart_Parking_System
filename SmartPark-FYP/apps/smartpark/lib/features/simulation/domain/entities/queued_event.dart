class QueuedEvent {
  const QueuedEvent({
    required this.eventId,
    required this.sequence,
    required this.timestamp,
  });

  final String eventId;
  final int sequence;
  final DateTime timestamp;
}
