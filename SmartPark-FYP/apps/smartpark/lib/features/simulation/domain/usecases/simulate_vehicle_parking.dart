import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class SimulateVehicleParking {
  const SimulateVehicleParking(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'SimulateVehicleParking is not implemented in Phase 1.',
    );
  }
}
