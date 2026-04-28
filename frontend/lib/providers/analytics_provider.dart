import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class AnalyticsProvider with ChangeNotifier {
  Map<String, dynamic>? _myStats;
  dynamic _teamStats; 
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  // New fields for Dashboards
  int activeUsers = 0;
  int pendingTasks = 0;
  List<Map<String, dynamic>> teamStatus = [];
  
  int totalUsers = 0;
  int activeSubscriptions = 0;
  int tasksToday = 0;
  double globalEfficiency = 0.0;
  List<Map<String, dynamic>> adminLogs = [];
  
  List<Map<String, dynamic>> capacityMatrix = [];
  String? revenueForecast;

  Map<String, dynamic>? get myStats => _myStats;
  dynamic get teamStats => _teamStats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void updateToken(String? token) {
    _token = token;
  }

  Future<void> fetchMyStats() async {
    if (_token == null) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.analyticsUrl}/me'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _myStats = data['data'];
      }
    } catch (e) {
      debugPrint('Error fetching my stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchManagerStats() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      // For now using mock or team endpoint
      final response = await http.get(
        Uri.parse('${AppConstants.analyticsUrl}/manager/summary'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        activeUsers = data['activeUsers'] ?? 0;
        pendingTasks = data['pendingTasks'] ?? 0;
        teamStatus = List<Map<String, dynamic>>.from(data['teamStatus'] ?? []);
      } else {
        _errorMessage = 'Failed to load manager stats';
      }
    } catch (e) {
      debugPrint('Error fetching manager stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAdminStats() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.analyticsUrl}/admin/summary'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        totalUsers = data['totalUsers'] ?? 0;
        activeSubscriptions = data['activeSubscriptions'] ?? 0;
        tasksToday = data['tasksToday'] ?? 0;
        globalEfficiency = (data['globalEfficiency'] ?? 0.0).toDouble();
        adminLogs = List<Map<String, dynamic>>.from(data['recentActivity'] ?? []);
      } else {
        _errorMessage = 'Failed to load admin stats';
      }
    } catch (e) {
      debugPrint('Error fetching admin stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchCapacityMatrix() async {
    if (_token == null) return;
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.analyticsUrl}/capacity'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        capacityMatrix = List<Map<String, dynamic>>.from(data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching capacity matrix: $e');
    }
  }
  
  Future<void> fetchRevenueForecast() async {
    if (_token == null) return;
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/ai/revenue-forecast'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        revenueForecast = data['forecast'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching revenue forecast: $e');
    }
  }

  Future<void> fetchTeamStats() async {
    await fetchManagerStats(); // Reuse for now
  }
}
