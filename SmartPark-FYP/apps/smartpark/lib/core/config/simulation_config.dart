/// Tunables for a future demonstration. Phase 1 does not enforce them yet.
class SimulationConfig {
  const SimulationConfig({
    this.tickInterval = const Duration(milliseconds: 50),
    this.defaultSpeed = 1,
    this.arrivalHold = const Duration(minutes: 15),
    this.confirmingReadings = 3,
    this.reflectionBudget = const Duration(seconds: 2),
  });

  final Duration tickInterval;
  final double defaultSpeed;
  final Duration arrivalHold;
  final int confirmingReadings;
  final Duration reflectionBudget;
}
