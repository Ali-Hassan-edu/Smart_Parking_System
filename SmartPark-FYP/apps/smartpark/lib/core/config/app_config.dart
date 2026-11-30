import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/config/api_config.dart';
import 'package:smartpark/core/config/simulation_config.dart';

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.api,
    required this.simulation,
  });

  factory AppConfig.forEnvironment(AppEnvironment environment) {
    return AppConfig(
      environment: environment,
      api: ApiConfig.fromEnvironment(environment),
      simulation: const SimulationConfig(),
    );
  }

  final AppEnvironment environment;
  final ApiConfig api;
  final SimulationConfig simulation;
}
