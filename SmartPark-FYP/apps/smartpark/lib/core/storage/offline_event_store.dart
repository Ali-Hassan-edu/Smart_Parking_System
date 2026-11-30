abstract interface class OfflineEventStore {
  Future<void> enqueue(Map<String, Object?> event);
  Future<List<Map<String, Object?>>> pending();
  Future<void> markProcessed(String eventId);
}
