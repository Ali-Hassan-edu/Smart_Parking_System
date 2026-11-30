import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class VehicleParkingEvent extends SimulationEvent {
  VehicleParkingEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.bayCode,
  }) : super(
         eventType: SimulationEventType.vehicleParking,
         payload: {'bayCode': bayCode},
       );

  final String bayCode;
}
