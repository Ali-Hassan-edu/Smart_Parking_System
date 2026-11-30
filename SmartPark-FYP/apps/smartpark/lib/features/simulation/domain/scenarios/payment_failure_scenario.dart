import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class PaymentFailureScenario {
  const PaymentFailureScenario();

  String get id => 'payment-failure';
  String get description => 'A simulated wallet payment fails.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'PaymentFailureScenario is not implemented in Phase 1.',
    );
  }
}
