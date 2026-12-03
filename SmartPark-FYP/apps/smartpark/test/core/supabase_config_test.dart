import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/supabase/supabase_config.dart';

void main() {
  test('supabase stays unconfigured when dart defines are absent', () {
    expect(SupabaseConfig.isConfigured, isFalse);
  });
}
