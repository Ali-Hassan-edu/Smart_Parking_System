import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';

abstract interface class SimulationRepository {
  Future<void> publish(SimulationEvent event);
  Future<List<SimulationEvent>> recent(String facilityId);
}
