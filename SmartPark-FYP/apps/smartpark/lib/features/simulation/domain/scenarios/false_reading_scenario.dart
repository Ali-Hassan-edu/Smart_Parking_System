import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class FalseReadingScenario {
  const FalseReadingScenario();

  String get id => 'false-reading';
  String get description => 'A single contradictory reading is ignored.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'FalseReadingScenario is not implemented in Phase 1.',
    );
  }
}
