import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class EngagementProvider with ChangeNotifier {
  List<dynamic> _leaderboard = [];
  Map<String, dynamic>? _myStats;
  List<dynamic> _myBadges = [];
  bool _isLoading = false;
  String? _token;

  List<dynamic> get leaderboard => _leaderboard;
  Map<String, dynamic>? get myStats => _myStats;
  List<dynamic> get myBadges => _myBadges;
  bool get isLoading => _isLoading;

  void updateToken(String? token) {
    _token = token;
    if (token != null) {
      fetchEngagementData();
    }
  }

  Future<void> fetchEngagementData() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final responses = await Future.wait([
        http.get(Uri.parse('${AppConstants.baseUrl}/engagement/stats'), headers: {'Authorization': 'Bearer $_token'}),
        http.get(Uri.parse('${AppConstants.baseUrl}/engagement/leaderboard'), headers: {'Authorization': 'Bearer $_token'}),
      ]);

      if (responses[0].statusCode == 200) {
        final data = json.decode(responses[0].body)['data'];
        _myStats = data['stats'];
        _myBadges = data['badges'];
      }

      if (responses[1].statusCode == 200) {
        _leaderboard = json.decode(responses[1].body)['data'];
      }
    } catch (e) {
      debugPrint('FetchEngagement Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
