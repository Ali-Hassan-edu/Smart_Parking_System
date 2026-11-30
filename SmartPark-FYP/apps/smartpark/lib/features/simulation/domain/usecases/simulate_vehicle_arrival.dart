import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class SimulateVehicleArrival {
  const SimulateVehicleArrival(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'SimulateVehicleArrival is not implemented in Phase 1.',
    );
  }
}
