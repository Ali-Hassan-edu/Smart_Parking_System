import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class VehicleArrivalEvent extends SimulationEvent {
  VehicleArrivalEvent({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,
    required this.vehicleId,
  }) : super(
         eventType: SimulationEventType.vehicleArrival,
         payload: {'vehicleId': vehicleId},
       );

  final String vehicleId;
}
