import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/config/environment_config.dart';
import 'package:smartpark/core/network/api_base_url.dart';

class ApiConfig {
  const ApiConfig({
    required this.environment,
    required this.baseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  factory ApiConfig.fromEnvironment(AppEnvironment environment) {
    final defined = EnvironmentConfig.apiBaseUrl;
    return ApiConfig(
      environment: environment,
      baseUrl: defined.isNotEmpty ? defined : resolveDefaultApiBaseUrl(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    );
  }

  final AppEnvironment environment;
  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
}
