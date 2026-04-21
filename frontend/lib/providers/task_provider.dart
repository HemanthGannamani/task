import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';
import 'package:task_management_app/services/socket_service.dart';

class TaskState {
  final List<dynamic> tasks;
  final bool isLoading;
  final String? error;

  TaskState({this.tasks = const [], this.isLoading = false, this.error});

  TaskState copyWith({List<dynamic>? tasks, bool? isLoading, String? error}) {
    return TaskState(
      tasks: tasks ?? this.tasks,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class TaskProvider extends ChangeNotifier {
  final String _baseUrl = AppConstants.tasksUrl;
  String? _token;
  TaskState _state = TaskState();

  TaskState get state => _state;

  void updateSocket(SocketService socket) {
    socket.on('task_updated', (data) {
      if (data['type'] == 'CREATE') {
        _state = _state.copyWith(tasks: [data['task'], ..._state.tasks]);
      } else if (data['type'] == 'UPDATE') {
        final updatedTask = data['task'];
        _state = _state.copyWith(
          tasks: _state.tasks.map((t) => t['id'] == updatedTask['id'] ? updatedTask : t).toList(),
        );
      } else if (data['type'] == 'DELETE') {
        final taskId = data['taskId'];
        _state = _state.copyWith(
          tasks: _state.tasks.where((t) => t['id'] != taskId).toList(),
        );
      }
      notifyListeners();
    });
  }

  void updateToken(String? token) {
    _token = token;
    if (token != null) {
      fetchTasks();
    }
  }

  Future<void> fetchTasks() async {
    if (_token == null) return;

    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse(_baseUrl),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final data = json.decode(response.body);
      if (data['success']) {
        _state = _state.copyWith(tasks: data['data'], isLoading: false);
      } else {
        _state = _state.copyWith(isLoading: false, error: data['message']);
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    } finally {
      notifyListeners();
    }
  }

  Future<bool> createTask(Map<String, dynamic> taskData) async {
    if (_token == null) return false;

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode(taskData),
      );
      final data = json.decode(response.body);
      if (data['success']) {
        fetchTasks(); // Refresh list
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateTaskStatus(int taskId, String status) async {
    if (_token == null) return false;

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/$taskId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({'status': status}),
      );
      final data = json.decode(response.body);
      if (data['success']) {
        fetchTasks(); // Refresh list
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
}
