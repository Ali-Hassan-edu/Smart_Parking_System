import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class BookingConflictScenario {
  const BookingConflictScenario();

  String get id => 'booking-conflict';
  String get description => 'Two reservations overlap on one bay.';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      'BookingConflictScenario is not implemented in Phase 1.',
    );
  }
}
