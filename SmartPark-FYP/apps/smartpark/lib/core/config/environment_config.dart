import 'package:smartpark/app/app_environment.dart';

/// Reads compile-time configuration supplied with --dart-define.
abstract final class EnvironmentConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const demoMode = bool.fromEnvironment('DEMO_MODE');

  static AppEnvironment resolve(AppEnvironment fallback) {
    return fallback;
  }
}
