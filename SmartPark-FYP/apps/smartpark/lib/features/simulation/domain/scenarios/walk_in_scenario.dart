import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class WalkInScenario {
  const WalkInScenario();

  String get id => 'walk-in';
  String get description =>
      'An operator registers a vehicle without a reservation.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError('WalkInScenario is not implemented in Phase 1.');
  }
}
