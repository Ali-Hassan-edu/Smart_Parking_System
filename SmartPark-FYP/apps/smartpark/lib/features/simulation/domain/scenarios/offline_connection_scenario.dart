import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class OfflineConnectionScenario {
  const OfflineConnectionScenario();

  String get id => 'offline-connection';
  String get description => 'The simulator loses connectivity.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'OfflineConnectionScenario is not implemented in Phase 1.',
    );
  }
}
