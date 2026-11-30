import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class GenerateSensorReading {
  const GenerateSensorReading(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'GenerateSensorReading is not implemented in Phase 1.',
    );
  }
}
