// You can use WalkProvider.startSocket instead; keep this helper for more control.
import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketManager {
  IO.Socket? socket;
  void connect(String serverUrl) {
    socket = IO.io(serverUrl + '/walk', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });
  }

  void joinSession(String sessionId) {
    socket?.emit('join_session', {'sessionId': sessionId});
  }

  void leaveSession(String sessionId) {
    socket?.emit('leave_session', {'sessionId': sessionId});
  }

  void dispose() {
    socket?.dispose();
  }
}
