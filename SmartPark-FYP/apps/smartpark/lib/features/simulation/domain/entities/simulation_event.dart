import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class SimulationEvent {
  const SimulationEvent({
    required this.eventId,
    required this.eventType,
    required this.source,
    required this.facilityId,
    required this.deviceId,
    required this.timestamp,
    required this.sequence,
    this.schemaVersion = 1,
    this.payload = const {},
  });

  final String eventId;
  final SimulationEventType eventType;
  final String source;
  final String facilityId;
  final String deviceId;
  final DateTime timestamp;
  final int sequence;
  final int schemaVersion;
  final Map<String, Object?> payload;
}
