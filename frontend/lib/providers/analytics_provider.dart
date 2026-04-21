import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class AnalyticsProvider with ChangeNotifier {
  Map<String, dynamic>? _myStats;
  dynamic _teamStats; // Use dynamic to allow for aggregated Map or raw List
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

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
      } else {
        _errorMessage = 'Failed to load stats.';
      }
    } catch (e) {
      _errorMessage = 'Connection error.';
      debugPrint('Error fetching my stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTeamStats() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.analyticsUrl}/team'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> rawList = data['data'] ?? [];
        
        // Aggregate for Manager Dashboard summary map
        int totalTasks = 0;
        int completedToday = 0;
        int delayedTasks = 0;
        int activeCount = 0;
        double totalScore = 0;

        for (var user in rawList) {
          totalTasks += (user['activeTasks'] as num? ?? 0).toInt() + (user['completedTasks'] as num? ?? 0).toInt();
          completedToday += (user['completedTasks'] as num? ?? 0).toInt();
          delayedTasks += (user['delayedTasks'] as num? ?? 0).toInt();
          if (user['status'] == 'Online') activeCount++;
          totalScore += double.tryParse(user['productivityScore']?.toString() ?? '0') ?? 0;
        }

        _teamStats = {
          'totalTasks': totalTasks,
          'completedToday': completedToday,
          'delayedTasks': delayedTasks,
          'activeCount': activeCount,
          'efficiency': rawList.isEmpty ? 0 : (totalScore / rawList.length).toStringAsFixed(1),
          'velocity': 12, // Mock growth
          'idleUsers': rawList.length - activeCount,
        };
      }
    } catch (e) {
      debugPrint('Error fetching team stats: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
