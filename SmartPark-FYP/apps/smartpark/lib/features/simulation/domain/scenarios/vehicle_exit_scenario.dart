import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class VehicleExitScenario {
  const VehicleExitScenario();

  String get id => 'vehicle-exit';
  String get description => 'A vehicle is authorized at the exit gate.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'VehicleExitScenario is not implemented in Phase 1.',
    );
  }
}
