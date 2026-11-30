export class SimulationClock {
  constructor(start = new Date('2026-01-01T00:00:00.000Z')) {
    this.now = new Date(start.toISOString());
    this.paused = true;
    this.speed = 1;
  }

  pause() {
    this.paused = true;
    return this.now;
  }

  resume() {
    this.paused = false;
    return this.now;
  }

  advance(milliseconds) {
    if (this.paused) {
      return this.now;
    }
    this.now = new Date(this.now.getTime() + milliseconds * this.speed);
    return this.now;
  }

  jumpTo(instant) {
    this.now = new Date(instant.toISOString());
    return this.now;
  }
}
