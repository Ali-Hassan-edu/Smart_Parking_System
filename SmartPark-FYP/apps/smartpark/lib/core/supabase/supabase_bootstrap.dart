import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smartpark/core/supabase/supabase_config.dart';
import 'package:smartpark/core/utils/logger.dart';

/// Starts the Supabase client when the public project settings are present.
abstract final class SupabaseBootstrap {
  static var _ready = false;

  static Future<void> initialize() async {
    if (!SupabaseConfig.isConfigured) {
      AppLogger('supabase').info(
        'SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY is missing. Data calls stay closed.',
      );
      return;
    }
    if (_ready) {
      return;
    }
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    _ready = true;
  }

  static SupabaseClient? get clientOrNull =>
      _ready ? Supabase.instance.client : null;
}
