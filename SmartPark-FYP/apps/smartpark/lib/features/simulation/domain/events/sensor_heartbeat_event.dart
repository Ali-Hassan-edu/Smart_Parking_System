import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class SensorHeartbeatEvent extends SimulationEvent {
  SensorHeartbeatEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
  }) : super(eventType: SimulationEventType.sensorHeartbeat, payload: const {});
}
