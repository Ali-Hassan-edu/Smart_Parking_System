import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class SensorFaultEvent extends SimulationEvent {
  SensorFaultEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.reason,
  }) : super(
         eventType: SimulationEventType.sensorFault,
         payload: {'reason': reason},
       );

  final String reason;
}
