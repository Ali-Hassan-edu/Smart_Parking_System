import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';

/// Refreshes confirmed parking state from Supabase Realtime.
class SupabaseLiveSync extends Notifier<String> {
  RealtimeChannel? _channel;

  @override
  String build() {
    ref.listen(authSessionControllerProvider, (previous, next) {
      _bind(next.signedIn);
    });
    ref.onDispose(_close);
    Future<void>.microtask(() {
      _bind(ref.read(authSessionControllerProvider).signedIn);
    });
    return 'idle';
  }

  void _bind(bool signedIn) {
    _close();
    final client = SupabaseGateway.requireClientOrNull();
    if (!signedIn || client == null) {
      state = 'signed-out';
      return;
    }
    final channel = client.channel('smartpark-confirmed-state');
    for (final table in [
      'parking_slots',
      'bookings',
      'parking_sessions',
      'virtual_sensors',
      'wallets',
      'notifications',
      'alerts',
      'gate_events',
      'entry_requests',
    ]) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        callback: (_) {
          ref.read(liveRevisionProvider.notifier).bump();
        },
      );
    }
    _channel = channel;
    channel.subscribe((status, _) {
      state = status.name;
      if (status == RealtimeSubscribeStatus.subscribed) {
        ref.read(liveRevisionProvider.notifier).bump();
      }
    });
  }

  void _close() {
    final channel = _channel;
    _channel = null;
    if (channel != null) {
      SupabaseGateway.requireClientOrNull()?.removeChannel(channel);
    }
  }
}

final supabaseLiveSyncProvider = NotifierProvider<SupabaseLiveSync, String>(
  SupabaseLiveSync.new,
);
