import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class InvalidTicketScenario {
  const InvalidTicketScenario();

  String get id => 'invalid-ticket';
  String get description => 'A gate rejects an unknown ticket.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'InvalidTicketScenario is not implemented in Phase 1.',
    );
  }
}
