import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/utils/logger.dart';

/// Startup hook. Plugin warm-up stays deferred until each service is implemented.
abstract final class AppInitializer {
  static Future<void> initialize(AppEnvironment environment) async {
    AppLogger('bootstrap').info('Starting SmartPark (${environment.label}).');
  }
}
