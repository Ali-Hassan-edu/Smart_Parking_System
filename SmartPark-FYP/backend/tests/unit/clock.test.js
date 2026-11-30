import { SimulationClock } from '../../src/simulator/simulation_clock.js';

describe('simulation clock', () => {
  test('does not advance while paused', () => {
    const clock = new SimulationClock(new Date('2026-01-01T00:00:00.000Z'));
    clock.advance(60_000);
    expect(clock.now.toISOString()).toBe('2026-01-01T00:00:00.000Z');
  });

  test('advances by the speed multiplier after resume', () => {
    const clock = new SimulationClock(new Date('2026-01-01T00:00:00.000Z'));
    clock.resume();
    clock.speed = 2;
    clock.advance(60_000);
    expect(clock.now.toISOString()).toBe('2026-01-01T00:02:00.000Z');
  });
});
