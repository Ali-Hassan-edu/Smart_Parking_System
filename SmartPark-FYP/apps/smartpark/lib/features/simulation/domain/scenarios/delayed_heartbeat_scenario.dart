import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class DelayedHeartbeatScenario {
  const DelayedHeartbeatScenario();

  String get id => 'delayed-heartbeat';
  String get description => 'Heartbeats arrive late.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'DelayedHeartbeatScenario is not implemented in Phase 1.',
    );
  }
}
