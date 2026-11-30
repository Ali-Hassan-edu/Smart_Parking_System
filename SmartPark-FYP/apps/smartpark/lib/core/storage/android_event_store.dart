import 'package:smartpark/core/storage/offline_event_store.dart';

class AndroidEventStore implements OfflineEventStore {
  const AndroidEventStore();

  @override
  Future<void> enqueue(Map<String, Object?> event) {
    throw UnimplementedError(
      'Android SQLite event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<Map<String, Object?>>> pending() {
    throw UnimplementedError(
      'Android SQLite event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> markProcessed(String eventId) {
    throw UnimplementedError(
      'Android SQLite event storage is not implemented in Phase 1.',
    );
  }
}
