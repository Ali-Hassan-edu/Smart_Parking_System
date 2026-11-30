import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/socket_connection_state.dart';
import 'package:smartpark/core/providers/socket_provider.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';

class LiveRevision extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final liveRevisionProvider = NotifierProvider<LiveRevision, int>(
  LiveRevision.new,
);

class LiveConnection extends Notifier<SocketConnectionState> {
  var _disposed = false;

  @override
  SocketConnectionState build() {
    ref.listen(authSessionControllerProvider, (previous, next) {
      final socket = ref.read(socketServiceProvider);
      final token = next.session?.token;
      if (!next.signedIn || token == null) {
        socket.disconnect();
        state = SocketConnectionState.disconnected;
        return;
      }
      socket.connect(
        token: token,
        onConnected: (reconnected) {
          if (_disposed) {
            return;
          }
          state = SocketConnectionState.connected;
          if (reconnected) {
            ref.read(liveRevisionProvider.notifier).bump();
          }
        },
      );
      socket.on('slot.updated', (_) {
        if (!_disposed) {
          ref.read(liveRevisionProvider.notifier).bump();
        }
      });
      socket.on('booking.created', (_) => _bump());
      socket.on('booking.cancelled', (_) => _bump());
      socket.on('booking.expired', (_) => _bump());
    });
    ref.onDispose(() => _disposed = true);
    return SocketConnectionState.disconnected;
  }

  void _bump() {
    if (!_disposed) {
      ref.read(liveRevisionProvider.notifier).bump();
    }
  }
}

final liveConnectionProvider =
    NotifierProvider<LiveConnection, SocketConnectionState>(LiveConnection.new);
