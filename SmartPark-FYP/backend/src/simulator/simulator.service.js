import { SimulationClock } from './simulation_clock.js';

export class SimulatorService {
  constructor(clock = new SimulationClock()) {
    this.clock = clock;
  }

  status() {
    return {
      running: false,
      paused: this.clock.paused,
      now: this.clock.now.toISOString(),
      authoritative: false,
    };
  }
}
