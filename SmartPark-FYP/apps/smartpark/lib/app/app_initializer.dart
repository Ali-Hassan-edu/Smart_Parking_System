import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/supabase/supabase_bootstrap.dart';
import 'package:smartpark/core/utils/logger.dart';

/// Startup hook. Supabase starts only when the public client defines are present.
abstract final class AppInitializer {
  static Future<void> initialize(AppEnvironment environment) async {
    AppLogger('bootstrap').info('Starting SmartPark (${environment.label}).');
    await SupabaseBootstrap.initialize();
  }
}
