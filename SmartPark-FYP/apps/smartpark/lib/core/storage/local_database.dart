/// Android persistence will use sqflite. Web and Windows use separate stores.
class LocalDatabase {
  const LocalDatabase();

  Future<void> open() {
    throw UnimplementedError(
      'Local database open is not implemented in Phase 1.',
    );
  }
}
