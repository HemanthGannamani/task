import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class TimeLogState {
  final List<dynamic> logs;
  final bool isLoading;

  TimeLogState({this.logs = const [], this.isLoading = false});

  TimeLogState copyWith({List<dynamic>? logs, bool? isLoading}) {
    return TimeLogState(
      logs: logs ?? this.logs,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class TimeLogProvider extends ChangeNotifier {
  final String _baseUrl = AppConstants.timeLogsUrl;
  String? _token;
  TimeLogState _state = TimeLogState();
  int? _activeLogId;

  TimeLogState get state => _state;
  int? get activeLogId => _activeLogId;
  bool get isRunning => _activeLogId != null;

  void updateToken(String? token) {
    _token = token;
  }

  Future<bool> startTimer(int taskId) async {
    return await startLog(taskId);
  }

  Future<bool> stopTimer() async {
    if (_activeLogId == null) return false;
    return await stopLog(_activeLogId!);
  }

  Future<bool> startLog(int taskId) async {
    if (_token == null) return false;

    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/start'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({'task_id': taskId}),
      );
      final data = json.decode(response.body);
      
      if (data['success'] && data['data'] != null) {
        _activeLogId = data['data']['id'];
      }
      
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return data['success'] ?? false;
    } catch (_) {
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> stopLog(int logId, {String? description}) async {
    if (_token == null) return false;

    _state = _state.copyWith(isLoading: true);
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/stop'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'time_log_id': logId,
          'description': description,
        }),
      );
      final data = json.decode(response.body);
      
      if (data['success']) {
        if (_activeLogId == logId) _activeLogId = null;
      }

      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return data['success'] ?? false;
    } catch (_) {
      _state = _state.copyWith(isLoading: false);
      notifyListeners();
      return false;
    }
  }
}
