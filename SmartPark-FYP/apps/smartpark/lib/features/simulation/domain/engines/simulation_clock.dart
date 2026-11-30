/// Controllable demonstration clock. It does not change the device clock.
class SimulationClock {
  SimulationClock({DateTime? start, this.speed = 1})
    : _current = (start ?? DateTime.now()).toUtc() {
    if (speed <= 0) {
      throw ArgumentError.value(speed, 'speed', 'Speed must be positive.');
    }
  }

  DateTime _current;
  double speed;
  bool _paused = true;

  DateTime get now => _current;
  bool get isPaused => _paused;

  void pause() => _paused = true;

  void resume() => _paused = false;

  void setSpeed(double value) {
    if (value <= 0) {
      throw ArgumentError.value(value, 'speed', 'Speed must be positive.');
    }
    speed = value;
  }

  void advance(Duration elapsed) {
    if (_paused || elapsed <= Duration.zero) {
      return;
    }
    final scaled = (elapsed.inMicroseconds * speed).round();
    _current = _current.add(Duration(microseconds: scaled));
  }

  void jumpTo(DateTime time) {
    _current = time.toUtc();
  }

  void reset({DateTime? start}) {
    _current = (start ?? DateTime.utc(2026, 1, 1)).toUtc();
    _paused = true;
    speed = 1;
  }
}
