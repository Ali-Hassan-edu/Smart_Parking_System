import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class VehicleEntryScenario {
  const VehicleEntryScenario();

  String get id => 'vehicle-entry';
  String get description => 'A vehicle is authorized at the entry gate.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'VehicleEntryScenario is not implemented in Phase 1.',
    );
  }
}
