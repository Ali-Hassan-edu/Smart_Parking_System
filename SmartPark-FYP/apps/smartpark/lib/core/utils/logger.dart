import 'package:flutter/foundation.dart';

class AppLogger {
  const AppLogger(this.name);

  final String name;

  void info(String message) => debugPrint('[$name] $message');

  void error(String message) => debugPrint('[$name] ERROR $message');
}
