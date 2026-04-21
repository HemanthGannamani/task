import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:task_management_app/utils/constants.dart';

class SocketService {
  io.Socket? _socket;
  String? _token;
  Map<String, dynamic>? _user;

  void update(String? token, Map<String, dynamic>? user) {
    if (_token == token && _user?['id'] == user?['id']) return;
    _token = token;
    _user = user;
    _initSocket();
  }

  void _initSocket() {
    if (_token == null || _user == null) {
      _socket?.disconnect();
      return;
    }

    _socket = io.io(AppConstants.baseUrl.replaceAll('/api/v1', ''), <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket!.onConnect((_) {
      debugPrint('[SOCKET] Connected to backend');
      _socket!.emit('register', _user!['id']);
    });

    _socket!.onDisconnect((_) => debugPrint('[SOCKET] Disconnected'));
  }

  io.Socket? get socket => _socket;

  void on(String event, Function(dynamic) handler) {
    _socket?.on(event, handler);
  }

  void off(String event) {
    _socket?.off(event);
  }

  void emit(String event, dynamic data) {
    _socket?.emit(event, data);
  }
}
