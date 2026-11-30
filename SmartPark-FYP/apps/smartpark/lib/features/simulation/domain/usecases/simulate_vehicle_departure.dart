import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class SimulateVehicleDeparture {
  const SimulateVehicleDeparture(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'SimulateVehicleDeparture is not implemented in Phase 1.',
    );
  }
}
