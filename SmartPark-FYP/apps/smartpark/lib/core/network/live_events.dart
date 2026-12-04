import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts server changes seen through Supabase realtime. Screens reload their data when it changes.
class LiveRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final liveRevisionProvider = NotifierProvider<LiveRevision, int>(
  LiveRevision.new,
);
