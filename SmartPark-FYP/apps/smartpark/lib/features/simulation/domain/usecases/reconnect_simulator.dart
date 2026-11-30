import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class ReconnectSimulator {
  const ReconnectSimulator(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'ReconnectSimulator is not implemented in Phase 1.',
    );
  }
}
