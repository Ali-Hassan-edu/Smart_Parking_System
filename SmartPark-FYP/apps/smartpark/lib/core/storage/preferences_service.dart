import 'package:smartpark/core/storage/storage_interface.dart';

class PreferencesService implements KeyValueStore {
  const PreferencesService();

  @override
  Future<String?> read(String key) {
    throw UnimplementedError('Preferences read is not implemented in Phase 1.');
  }

  @override
  Future<void> write(String key, String value) {
    throw UnimplementedError(
      'Preferences write is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> delete(String key) {
    throw UnimplementedError(
      'Preferences delete is not implemented in Phase 1.',
    );
  }
}
