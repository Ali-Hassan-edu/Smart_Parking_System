import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class StartSimulation {
  const StartSimulation(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError('StartSimulation is not implemented in Phase 1.');
  }
}
