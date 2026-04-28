import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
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

class TimeLogProvider extends ChangeNotifier with WidgetsBindingObserver {
  final String _baseUrl = AppConstants.timeLogsUrl;
  String? _token;
  TimeLogState _state = TimeLogState();
  int? _activeLogId;
  DateTime? _pausedTime;
  Timer? _idleTimer;

  TimeLogProvider() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedTime = DateTime.now();
      // Auto stop after 10 minutes of background/idle
      if (_activeLogId != null) {
        _idleTimer = Timer(const Duration(minutes: 10), () {
          stopLog(_activeLogId!, description: 'Auto-paused due to inactivity');
        });
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedTime != null) {
        final diff = DateTime.now().difference(_pausedTime!);
        if (diff.inMinutes < 10) {
          _idleTimer?.cancel(); // Cancel idle stop if they returned quickly
        }
      }
      _pausedTime = null;
    }
  }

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
