import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';

/// Refreshes confirmed parking state from Supabase Realtime.
class SupabaseLiveSync extends Notifier<String> {
  RealtimeChannel? _channel;
  Timer? _batch;
  Timer? _reconcile;
  String? _userId;
  int _generation = 0;
  bool _disposed = false;

  @override
  String build() {
    ref.listen(authSessionControllerProvider, (previous, next) {
      _bind(next.signedIn ? next.session?.userId : null);
    });
    ref.onDispose(() {
      _disposed = true;
      _close();
    });
    Future<void>.microtask(() {
      if (_disposed) return;
      final auth = ref.read(authSessionControllerProvider);
      _bind(auth.signedIn ? auth.session?.userId : null);
    });
    return 'idle';
  }

  void _bind(String? userId) {
    if (_disposed || (_channel != null && userId == _userId)) return;
    _close();
    _userId = userId;
    final client = SupabaseGateway.requireClientOrNull();
    if (userId == null || client == null) {
      state = 'signed-out';
      return;
    }
    state = 'connecting';
    final channel = client.channel(
      'smartpark-confirmed-state-${++_generation}',
    );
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
      // Realtime cannot apply row policies to DELETE payloads. Deleted rows
      // are reconciled by the authoritative refresh instead.
      for (final event in [
        PostgresChangeEvent.insert,
        PostgresChangeEvent.update,
      ]) {
        channel.onPostgresChanges(
          event: event,
          schema: 'public',
          table: table,
          callback: (_) {
            if (!identical(_channel, channel)) return;
            _batch ??= Timer(const Duration(milliseconds: 120), () {
              _batch = null;
              _refresh();
            });
          },
        );
      }
    }
    _channel = channel;
    channel.subscribe((status, _) {
      if (!identical(_channel, channel)) return;
      state = status.name;
      if (status == RealtimeSubscribeStatus.subscribed) {
        _refresh();
      }
    });
    // Reconcile missed changes during a disconnect and time-based bay holds
    // that enter their active window without a database write.
    _reconcile = Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
  }

  void _refresh() {
    if (!_disposed && _channel != null) {
      SupabaseGateway.markChanged();
      ref.read(liveRevisionProvider.notifier).bump();
    }
  }

  void _close() {
    _batch?.cancel();
    _batch = null;
    _reconcile?.cancel();
    _reconcile = null;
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
