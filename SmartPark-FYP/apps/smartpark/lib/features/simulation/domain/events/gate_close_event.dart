import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class GateCloseEvent extends SimulationEvent {
  GateCloseEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.direction,
  }) : super(
         eventType: SimulationEventType.gateClose,
         payload: {'direction': direction},
       );

  final String direction;
}
