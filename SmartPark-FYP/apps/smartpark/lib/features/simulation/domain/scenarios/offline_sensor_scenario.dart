import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class OfflineSensorScenario {
  const OfflineSensorScenario();

  String get id => 'offline-sensor';
  String get description => 'A sensor stops reporting.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'OfflineSensorScenario is not implemented in Phase 1.',
    );
  }
}
