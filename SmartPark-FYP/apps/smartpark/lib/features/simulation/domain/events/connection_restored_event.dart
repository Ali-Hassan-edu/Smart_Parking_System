import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class ConnectionRestoredEvent extends SimulationEvent {
  ConnectionRestoredEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
  }) : super(
         eventType: SimulationEventType.connectionRestored,
         payload: const {},
       );
}
