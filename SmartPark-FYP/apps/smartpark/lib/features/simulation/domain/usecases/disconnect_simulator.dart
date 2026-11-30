import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class DisconnectSimulator {
  const DisconnectSimulator(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'DisconnectSimulator is not implemented in Phase 1.',
    );
  }
}
