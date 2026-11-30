import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class StuckSensorScenario {
  const StuckSensorScenario();

  String get id => 'stuck-sensor';
  String get description => 'A sensor repeats one value.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'StuckSensorScenario is not implemented in Phase 1.',
    );
  }
}
