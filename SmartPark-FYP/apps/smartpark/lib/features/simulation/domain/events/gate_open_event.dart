import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class GateOpenEvent extends SimulationEvent {
  GateOpenEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.direction,
  }) : super(
         eventType: SimulationEventType.gateOpen,
         payload: {'direction': direction},
       );

  final String direction;
}
