import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class NoShowScenario {
  const NoShowScenario();

  String get id => 'no-show';
  String get description => 'A reservation passes the arrival hold.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError('NoShowScenario is not implemented in Phase 1.');
  }
}
