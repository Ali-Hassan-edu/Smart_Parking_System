import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:smartpark/core/network/socket_connection_state.dart';

class SocketService {
  SocketService({required this.baseUrl});

  final String baseUrl;
  SocketConnectionState state = SocketConnectionState.disconnected;
  io.Socket? _socket;
  final Set<String> _facilities = {};
  void Function(bool reconnected)? _onConnected;
  bool _hasConnected = false;

  void connect({
    required String token,
    required void Function(bool reconnected) onConnected,
  }) {
    disconnect();
    _hasConnected = false;
    _onConnected = onConnected;
    state = SocketConnectionState.connecting;
    final socket = io.io(
      baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableReconnection()
          .disableAutoConnect()
          .build(),
    );
    socket.onConnect((_) {
      state = SocketConnectionState.connected;
      for (final facilityId in _facilities) {
        socket.emit('facility.join', facilityId);
      }
      final reconnected = _hasConnected;
      _hasConnected = true;
      _onConnected?.call(reconnected);
    });
    socket.onDisconnect((_) {
      state = SocketConnectionState.disconnected;
    });
    socket.onConnectError((_) {
      state = SocketConnectionState.error;
    });
    _socket = socket;
    socket.connect();
  }

  void joinFacility(String facilityId) {
    _facilities.add(facilityId);
    _socket?.emit('facility.join', facilityId);
  }

  void on(String event, void Function(dynamic data) handler) {
    _socket?.on(event, handler);
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
    state = SocketConnectionState.disconnected;
  }
}
