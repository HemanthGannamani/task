import 'package:flutter/material.dart';
import 'package:task_management_app/services/socket_service.dart';

class PresenceProvider with ChangeNotifier {
  final SocketService _socketService = SocketService();
  final Set<String> _onlineUsers = {};
  final Map<String, String> _typingUsers = {}; // taskId -> userName

  Set<String> get onlineUsers => _onlineUsers;

  bool isUserOnline(String? userId) {
    if (userId == null) return false;
    return _onlineUsers.contains(userId);
  }

  String? getTypingUser(String taskId) {
    return _typingUsers[taskId];
  }

  void init() {
    _socketService.socket?.on('user_online', (userId) {
      _onlineUsers.add(userId.toString());
      notifyListeners();
    });

    _socketService.socket?.on('user_offline', (userId) {
      _onlineUsers.remove(userId.toString());
      notifyListeners();
    });

    _socketService.socket?.on('user_typing', (data) {
      final taskId = data['taskId'];
      final userName = data['userName'];
      final isTyping = data['isTyping'];

      if (isTyping) {
        _typingUsers[taskId] = userName;
      } else {
        _typingUsers.remove(taskId);
      }
      notifyListeners();
    });
  }
}
