import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class CommentProvider with ChangeNotifier {
  final Map<String, List<dynamic>> _taskComments = {}; // taskId -> comments
  bool _isLoading = false;
  String? _token;

  List<dynamic> getComments(String taskId) => _taskComments[taskId] ?? [];
  bool get isLoading => _isLoading;

  void updateToken(String? token) {
    _token = token;
  }

  Future<void> fetchComments(String taskId) async {
    if (_token == null) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/comments/task/$taskId'),
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _taskComments[taskId] = data['data'];
      }
    } catch (e) {
      debugPrint('FetchComments Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addComment(String taskId, String text) async {
    if (_token == null) return false;

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/comments'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'taskId': taskId,
          'comment': text, // Matching backend model field
        }),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 201 && data['success']) {
        if (_taskComments[taskId] == null) _taskComments[taskId] = [];
        _taskComments[taskId]!.add(data['data']);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('AddComment Error: $e');
      return false;
    }
  }
}
