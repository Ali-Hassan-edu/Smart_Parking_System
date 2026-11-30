import 'package:smartpark/core/storage/offline_event_store.dart';

class WebEventStore implements OfflineEventStore {
  const WebEventStore();

  @override
  Future<void> enqueue(Map<String, Object?> event) {
    throw UnimplementedError(
      'Web offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<Map<String, Object?>>> pending() {
    throw UnimplementedError(
      'Web offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> markProcessed(String eventId) {
    throw UnimplementedError(
      'Web offline event storage is not implemented in Phase 1.',
    );
  }
}
