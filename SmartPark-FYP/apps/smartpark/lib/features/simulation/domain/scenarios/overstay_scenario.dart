import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class OverstayScenario {
  const OverstayScenario();

  String get id => 'overstay';
  String get description => 'A session remains active after the booked end.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError('OverstayScenario is not implemented in Phase 1.');
  }
}
