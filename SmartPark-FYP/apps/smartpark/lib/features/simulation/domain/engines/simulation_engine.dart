import 'package:smartpark/core/config/simulation_config.dart';
import 'package:smartpark/features/simulation/domain/engines/simulation_clock.dart';

/// Owns the simulation clock. It does not move vehicles or authorize gates.
class SimulationEngine {
  SimulationEngine({SimulationClock? clock, SimulationConfig? config})
    : clock = clock ?? SimulationClock(start: DateTime.utc(2026, 1, 1)),
      config = config ?? const SimulationConfig();

  final SimulationClock clock;
  final SimulationConfig config;
  bool _running = false;

  bool get isRunning => _running;

  void start() {
    _running = true;
    clock.resume();
  }

  void pause() {
    _running = false;
    clock.pause();
  }

  void resume() {
    _running = true;
    clock.resume();
  }

  void reset() {
    _running = false;
    clock.reset();
  }

  void dispose() {
    _running = false;
    clock.pause();
  }
}
