import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class FullCapacityScenario {
  const FullCapacityScenario();

  String get id => 'full-capacity';
  String get description => 'Every bay is occupied.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'FullCapacityScenario is not implemented in Phase 1.',
    );
  }
}
