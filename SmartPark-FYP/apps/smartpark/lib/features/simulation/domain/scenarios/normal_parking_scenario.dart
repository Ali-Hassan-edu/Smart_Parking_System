import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class NormalParkingScenario {
  const NormalParkingScenario();

  String get id => 'normal-parking';
  String get description => 'A reserved vehicle arrives, parks, and leaves.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'NormalParkingScenario is not implemented in Phase 1.',
    );
  }
}
