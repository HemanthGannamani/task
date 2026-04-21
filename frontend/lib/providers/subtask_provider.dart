import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class SubtaskProvider extends ChangeNotifier {
  final String _baseUrl = '${AppConstants.baseUrl}/subtasks';
  String? _token;
  final Map<String, List<dynamic>> _subtasks = {}; // parentId -> list of subtasks
  bool _isLoading = false;

  Map<String, List<dynamic>> get subtasks => _subtasks;
  bool get isLoading => _isLoading;

  void updateToken(String? token) {
    _token = token;
  }

  List<dynamic> getSubtasksForTask(String parentId) {
    return _subtasks[parentId] ?? [];
  }

  Future<void> fetchSubtasks(String parentId) async {
    if (_token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/$parentId'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final data = json.decode(response.body);
      if (data['success']) {
        _subtasks[parentId] = data['data'];
      }
    } catch (e) {
      debugPrint('FetchSubtasks Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSubtask(Map<String, dynamic> subtaskData) async {
    if (_token == null) return false;

    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode(subtaskData),
      );
      final data = json.decode(response.body);
      if (data['success']) {
        final parentId = subtaskData['parentId'].toString();
        await fetchSubtasks(parentId);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('CreateSubtask Error: $e');
      return false;
    }
  }

  Future<bool> updateSubtaskStatus(String id, String status, String parentId) async {
    if (_token == null) return false;

    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl/$id/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({'status': status}),
      );
      final data = json.decode(response.body);
      if (data['success']) {
        await fetchSubtasks(parentId);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('UpdateSubtask Error: $e');
      return false;
    }
  }
}
