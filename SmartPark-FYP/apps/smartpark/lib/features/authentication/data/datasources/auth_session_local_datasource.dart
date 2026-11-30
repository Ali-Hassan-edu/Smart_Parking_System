import 'dart:convert';

import 'package:smartpark/core/storage/storage_interface.dart';
import 'package:smartpark/features/authentication/data/models/auth_session_model.dart';

class AuthSessionLocalDataSource {
  const AuthSessionLocalDataSource(this.store);

  final KeyValueStore store;
  static const storageKey = 'smartpark.session';

  Future<void> save(AuthSessionModel session) {
    return store.write(storageKey, session.encode());
  }

  Future<AuthSessionModel?> read() async {
    final raw = await store.read(storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return AuthSessionModel.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  }

  Future<void> clear() {
    return store.delete(storageKey);
  }
}
