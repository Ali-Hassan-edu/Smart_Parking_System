import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class RecalibrateSensor {
  const RecalibrateSensor(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'RecalibrateSensor is not implemented in Phase 1.',
    );
  }
}
