import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class VehicleDepartureEvent extends SimulationEvent {
  VehicleDepartureEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.bayCode,
  }) : super(
         eventType: SimulationEventType.vehicleDeparture,
         payload: {'bayCode': bayCode},
       );

  final String bayCode;
}
