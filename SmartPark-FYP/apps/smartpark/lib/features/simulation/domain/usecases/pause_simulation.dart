import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class PauseSimulation {
  const PauseSimulation(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError('PauseSimulation is not implemented in Phase 1.');
  }
}
