import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/simulation/domain/engines/simulation_clock.dart';

void main() {
  test('a paused clock does not advance', () {
    final clock = SimulationClock(start: DateTime.utc(2026, 1, 1, 8));
    clock.advance(const Duration(minutes: 10));
    expect(clock.now, DateTime.utc(2026, 1, 1, 8));
  });

  test('a resumed clock advances by the speed multiplier', () {
    final clock = SimulationClock(start: DateTime.utc(2026, 1, 1, 8));
    clock.setSpeed(2);
    clock.resume();
    clock.advance(const Duration(minutes: 10));
    expect(clock.now, DateTime.utc(2026, 1, 1, 8, 20));
  });

  test('jumpTo sets an exact UTC time', () {
    final clock = SimulationClock(start: DateTime.utc(2026, 1, 1));
    clock.jumpTo(DateTime.utc(2026, 6, 1, 12));
    expect(clock.now, DateTime.utc(2026, 6, 1, 12));
    expect(clock.now.isUtc, isTrue);
  });
}
