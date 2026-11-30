import 'dart:io';

import 'package:smartpark/core/storage/android_event_store.dart';
import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/windows_event_store.dart';

OfflineEventStore createOfflineEventStore() {
  if (Platform.isAndroid) {
    return const AndroidEventStore();
  }
  return const WindowsEventStore();
}
