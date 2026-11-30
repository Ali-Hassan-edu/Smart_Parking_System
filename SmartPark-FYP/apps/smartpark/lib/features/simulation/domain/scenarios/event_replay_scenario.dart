import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class EventReplayScenario {
  const EventReplayScenario();

  String get id => 'event-replay';
  String get description => 'Queued events are replayed in order.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'EventReplayScenario is not implemented in Phase 1.',
    );
  }
}
