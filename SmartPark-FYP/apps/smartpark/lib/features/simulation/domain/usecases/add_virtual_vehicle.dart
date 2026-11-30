import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class AddVirtualVehicle {
  const AddVirtualVehicle(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      'AddVirtualVehicle is not implemented in Phase 1.',
    );
  }
}
