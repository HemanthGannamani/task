import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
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
  List<Map<String, dynamic>> _offlineQueue = [];

  TaskProvider() {
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      if (!results.contains(ConnectivityResult.none)) {
        _syncOfflineQueue();
      }
    });
  }

  Future<void> _syncOfflineQueue() async {
    if (_offlineQueue.isEmpty || _token == null) return;
    
    final queue = List<Map<String, dynamic>>.from(_offlineQueue);
    _offlineQueue.clear();

    for (var action in queue) {
      if (action['type'] == 'UPDATE_STATUS') {
        await updateTaskStatus(action['taskId'], action['status'], isSyncing: true);
      }
    }
    _saveCache();
  }

  Future<void> _saveCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('cached_tasks', json.encode(_state.tasks));
    await prefs.setString('offline_queue', json.encode(_offlineQueue));
  }

  Future<void> _loadCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedTasksStr = prefs.getString('cached_tasks');
    final offlineQueueStr = prefs.getString('offline_queue');

    if (cachedTasksStr != null) {
      _state = _state.copyWith(tasks: json.decode(cachedTasksStr));
    }
    if (offlineQueueStr != null) {
      _offlineQueue = List<Map<String, dynamic>>.from(json.decode(offlineQueueStr));
    }
    notifyListeners();
  }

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
      _loadCache().then((_) => fetchTasks());
    }
  }

  Future<void> fetchTasks() async {
    if (_token == null) return;

    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) {
      // Offline mode, just use loaded cache
      return;
    }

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
        _saveCache();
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

  Future<bool> updateTaskStatus(int taskId, String status, {bool isSyncing = false}) async {
    if (_token == null) return false;

    // Optimistic UI update
    _state = _state.copyWith(
      tasks: _state.tasks.map((t) {
        if (t['id'] == taskId) {
          return {...t, 'status': status};
        }
        return t;
      }).toList(),
    );
    notifyListeners();
    
    if (!isSyncing) {
      _saveCache();
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) {
        // Queue action for offline support
        _offlineQueue.add({'type': 'UPDATE_STATUS', 'taskId': taskId, 'status': status});
        _saveCache();
        return true;
      }
    }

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
        if (!isSyncing) fetchTasks(); // Refresh list to get accurate server state
        return true;
      }
      return false;
    } catch (_) {
      if (!isSyncing) {
        _offlineQueue.add({'type': 'UPDATE_STATUS', 'taskId': taskId, 'status': status});
        _saveCache();
      }
      return false;
    }
  }
}
