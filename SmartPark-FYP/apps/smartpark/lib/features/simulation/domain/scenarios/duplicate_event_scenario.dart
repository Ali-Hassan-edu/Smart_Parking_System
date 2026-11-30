import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class DuplicateEventScenario {
  const DuplicateEventScenario();

  String get id => 'duplicate-event';
  String get description => 'A repeated event id is ignored.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'DuplicateEventScenario is not implemented in Phase 1.',
    );
  }
}
