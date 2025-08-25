import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/constants.dart';
import '../models/walk_session.dart';

class WalkProvider with ChangeNotifier {
  WalkSessionModel? _currentSession;
  List<WalkSessionModel> _pastSessions = [];
  List<LatLngPoint> _path = [];

  IO.Socket? _socket;

  WalkSessionModel? get currentSession => _currentSession;
  List<WalkSessionModel> get pastSessions => _pastSessions;
  List<LatLngPoint> get path => _path;
  bool get isWalking => _currentSession != null;

  /// --- SOCKET.IO ---
  void startSocket(String url) {
    print("[Socket] Connecting to $url...");
    _socket = IO.io(
      url,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .build(),
    );

    _socket?.onConnect((_) {
      print("[Socket] Connected! Socket ID: ${_socket?.id}");
      if (_currentSession != null) {
        print("[Socket] Joining session room: ${_currentSession!.id}");
        joinSessionRoom(_currentSession!.id);
      }
    });

    _socket?.onDisconnect((_) {
      print("[Socket] Disconnected");
    });

    _socket?.on('motion_stop', (data) {
      print("[Socket] Motion stop alert received: $data");
    });

    _socket?.connect();
  }

  void joinSessionRoom(String sessionId) {
    print("[Socket] Emitting join_session for sessionId: $sessionId");
    _socket?.emit('join_session', {'sessionId': sessionId});
  }

  void sendLocationUpdate(LatLngPoint point) {
    if (_socket != null && _currentSession != null) {
      print("[Socket] Sending location update: ${point.latitude}, ${point.longitude}");
      _socket?.emit('location_update', {
        'sessionId': _currentSession!.id,
        'lat': point.latitude,
        'lng': point.longitude,
        'timestamp': point.timestamp.toIso8601String(),
      });
      _path.add(point);
      notifyListeners();
    } else {
      print("[Socket] Cannot send location update. Socket or session is null");
    }
  }

  void disposeSocket() {
    print("[Socket] Disconnecting...");
    _socket?.disconnect();
    _socket = null;
  }

  /// --- WALK SESSION API ---
  /// --- WALK SESSION API ---
  Future<bool> startWalk(
      String token, {
        List<String>? guardians,
        Map<String, dynamic>? startPoint,
        Map<String, dynamic>? endPoint,
      }) async {
    final url = Uri.parse(AppConstants.walks);
    final body = {
      "guardianIds": guardians ?? [],
      "startPoint": startPoint,
      if (endPoint != null) "endPoint": endPoint,
    };

    try {
      final res = await http.post(url,
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
          body: jsonEncode(body));

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        _currentSession = WalkSessionModel.fromJson(data);
        _path = _currentSession?.path ?? [];
        joinSessionRoom(_currentSession!.id);
        notifyListeners();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("[API] Error in startWalk: $e");
      return false;
    }
  }

  Future<void> endWalk(String token, String sessionId) async {
    final url = Uri.parse("${AppConstants.baseUrl}/walk/$sessionId/end");
    print("[API] endWalk → PATCH $url");

    try {
      final res = await http.patch(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token"
        },
      );

      print("[API] endWalk response: ${res.statusCode} ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        _pastSessions.insert(0, WalkSessionModel.fromJson(data));
        print("[API] Walk ended successfully. Session moved to pastSessions");

        // Reset
        _currentSession = null;
        _path = [];
        notifyListeners();
      } else {
        print("[API] endWalk failed with status ${res.statusCode}");
      }
    } catch (e) {
      print("[API] Error in endWalk: $e");
    }
  }

}
