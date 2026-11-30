import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class SensorReadingEvent extends SimulationEvent {
  SensorReadingEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.occupied,
  }) : super(
         eventType: SimulationEventType.sensorReading,
         payload: {'occupied': occupied},
       );

  final bool occupied;
}
