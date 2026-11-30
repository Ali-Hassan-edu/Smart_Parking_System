/// Wall clock for display formatting. Simulation time uses SimulationClock.
class ClockService {
  const ClockService();

  DateTime nowUtc() => DateTime.now().toUtc();
}
