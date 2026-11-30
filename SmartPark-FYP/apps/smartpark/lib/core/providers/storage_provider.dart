import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/preferences_service.dart';
import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/storage/storage_factory.dart';

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => const SecureStorageService(),
);

final preferencesProvider = Provider<PreferencesService>(
  (ref) => const PreferencesService(),
);

final offlineEventStoreProvider = Provider<OfflineEventStore>(
  (ref) => createOfflineEventStore(),
);
