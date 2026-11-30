import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class ReplayQueuedEvents {
  const ReplayQueuedEvents(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'ReplayQueuedEvents is not implemented in Phase 1.',
    );
  }
}
