import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/web_event_store.dart';

OfflineEventStore createOfflineEventStore() => const WebEventStore();
