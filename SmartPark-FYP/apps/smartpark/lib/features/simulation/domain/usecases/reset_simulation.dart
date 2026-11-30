import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class ResetSimulation {
  const ResetSimulation(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError('ResetSimulation is not implemented in Phase 1.');
  }
}
