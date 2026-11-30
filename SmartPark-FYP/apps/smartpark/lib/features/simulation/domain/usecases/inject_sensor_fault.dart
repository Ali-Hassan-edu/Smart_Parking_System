import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class InjectSensorFault {
  const InjectSensorFault(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'InjectSensorFault is not implemented in Phase 1.',
    );
  }
}
