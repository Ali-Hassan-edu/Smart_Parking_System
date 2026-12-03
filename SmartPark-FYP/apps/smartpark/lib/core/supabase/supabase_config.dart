/// Public Supabase client settings. Values come from compile-time defines.
///
/// The publishable key is safe to ship in the app. The service role key is not
/// a client setting and must never be added here.
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
