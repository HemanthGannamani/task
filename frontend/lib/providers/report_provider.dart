import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../models/report.dart';
import '../utils/constants.dart';

class ReportProvider with ChangeNotifier {
  Report? _todayReport;
  Map<String, dynamic>? _todaySummary;
  bool _isLoading = false;
  final String _baseUrl = AppConstants.reportsUrl;
  String? _token;

  Report? get todayReport => _todayReport;
  Map<String, dynamic>? get todaySummary => _todaySummary;
  bool get isLoading => _isLoading;

  void updateToken(String? token) {
    _token = token;
  }

  Future<void> fetchTodaySummary() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/today-summary'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['success']) {
        _todaySummary = responseData['data'];
      }
    } catch (e) {
      debugPrint('FetchTodaySummary Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> downloadTeamReport(String startDate, String endDate) async {
    if (_token == null) return false;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/download?startDate=$startDate&endDate=$endDate'),
        headers: {'Authorization': 'Bearer $_token'},
      );

      if (response.statusCode == 200) {
        final directory = await getApplicationDocumentsDirectory();
        final filePath = '${directory.path}/team_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        
        // Open the file
        await OpenFilex.open(filePath);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('DownloadReport Error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitReport({
    required String summary,
    required String issues,
    required double totalHours,
    required List<dynamic> tasksWorked,
    File? file,
  }) async {
    if (_token == null) return false;
    _isLoading = true;
    notifyListeners();

    try {
      var request = http.MultipartRequest('POST', Uri.parse(_baseUrl));
      request.headers['Authorization'] = 'Bearer $_token';

      request.fields['notes'] = summary;
      request.fields['issues'] = issues;
      request.fields['totalHours'] = totalHours.toString();
      request.fields['tasksWorked'] = json.encode(tasksWorked);

      if (file != null) {
        request.files.add(await http.MultipartFile.fromPath('file', file.path));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      final responseData = json.decode(response.body);

      if ((response.statusCode == 201 || response.statusCode == 200) && responseData['success']) {
        _isLoading = false;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<List<dynamic>> fetchTeamReports() async {
    if (_token == null) return [];
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/team'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        return data['data'];
      }
      return [];
    } catch (e) {
      debugPrint('FetchTeamReports Error: $e');
      return [];
    }
  }
}
