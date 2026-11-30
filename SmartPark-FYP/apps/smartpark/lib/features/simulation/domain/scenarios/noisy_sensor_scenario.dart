import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class NoisySensorScenario {
  const NoisySensorScenario();

  String get id => 'noisy-sensor';
  String get description => 'Readings alternate before confirmation.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'NoisySensorScenario is not implemented in Phase 1.',
    );
  }
}
