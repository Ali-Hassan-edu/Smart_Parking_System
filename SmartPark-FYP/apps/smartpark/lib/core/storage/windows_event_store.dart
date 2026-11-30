import 'package:smartpark/core/storage/offline_event_store.dart';

class WindowsEventStore implements OfflineEventStore {
  const WindowsEventStore();

  @override
  Future<void> enqueue(Map<String, Object?> event) {
    throw UnimplementedError(
      'Windows offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<Map<String, Object?>>> pending() {
    throw UnimplementedError(
      'Windows offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> markProcessed(String eventId) {
    throw UnimplementedError(
      'Windows offline event storage is not implemented in Phase 1.',
    );
  }
}
