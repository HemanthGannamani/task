import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:task_management_app/utils/constants.dart';
import 'package:task_management_app/services/location_service.dart';

class AttendanceProvider with ChangeNotifier {
  Map<String, dynamic>? _currentAttendance;
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;
  StreamSubscription<Position>? _locationSubscription;

  Map<String, dynamic>? get currentAttendance => _currentAttendance;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void updateToken(String? token) {
    _token = token;
    if (token != null) fetchTodayAttendance();
  }

  void _startTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = LocationService.getPositionStream().listen((Position position) {
      _updateLiveLocation(position);
    });
  }

  void _stopTracking() {
    _locationSubscription?.cancel();
    _locationSubscription = null;
  }

  Future<void> _updateLiveLocation(Position position) async {
    if (_token == null) return;
    try {
      await http.put(
        Uri.parse('${AppConstants.baseUrl}/location/update'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'latitude': position.latitude,
          'longitude': position.longitude,
        }),
      );
    } catch (e) {
      debugPrint('Live Tracking Error: $e');
    }
  }

  Future<void> fetchTodayAttendance() async {
    if (_token == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/attendance/today'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _currentAttendance = data['data'];
        if (_currentAttendance != null && _currentAttendance!['loginTime'] != null && _currentAttendance!['logoutTime'] == null) {
          _startTracking();
        }
      }
    } catch (e) {
      debugPrint('FetchTodayAttendance Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> punchIn(Position position) async {
    if (_token == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/attendance/punch-in'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
        body: json.encode({
          'latitude': position.latitude,
          'longitude': position.longitude,
        }),
      );
      final data = json.decode(response.body);
      if ((response.statusCode == 201 || response.statusCode == 200) && data['success']) {
        _currentAttendance = data['data'];
        _startTracking();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Punch-in failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Connection error';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> punchOut() async {
    if (_token == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/attendance/punch-out'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );
      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _currentAttendance = data['data'];
        _stopTracking();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Punch-out failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Connection error';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _stopTracking();
    super.dispose();
  }
}
