import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class ResumeSimulation {
  const ResumeSimulation(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError('ResumeSimulation is not implemented in Phase 1.');
  }
}
