import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class HabitProvider with ChangeNotifier {
  List<dynamic> _habits = [];
  bool _isLoading = false;
  String? _token;

  List<dynamic> get habits => _habits;
  bool get isLoading => _isLoading;

  void updateToken(String? token) {
    _token = token;
  }

  Future<void> fetchHabits() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/habits'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        _habits = json.decode(response.body)['data'];
      }
    } catch (e) {
      debugPrint('Error fetching habits: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createHabit(String name, String frequency) async {
    if (_token == null) return;
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/habits'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token'
        },
        body: json.encode({'name': name, 'frequency': frequency}),
      );

      if (response.statusCode == 201) {
        await fetchHabits();
      }
    } catch (e) {
      debugPrint('Error creating habit: $e');
    }
  }

  Future<void> completeHabit(String id) async {
    if (_token == null) return;
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/habits/$id/complete'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        await fetchHabits();
      }
    } catch (e) {
      debugPrint('Error completing habit: $e');
    }
  }
}
