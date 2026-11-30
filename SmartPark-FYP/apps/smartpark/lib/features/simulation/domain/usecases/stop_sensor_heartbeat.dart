import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class StopSensorHeartbeat {
  const StopSensorHeartbeat(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'StopSensorHeartbeat is not implemented in Phase 1.',
    );
  }
}
