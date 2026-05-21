import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:task_management_app/utils/constants.dart';

class AuthState {
  final String? token;
  final Map<String, dynamic>? user;
  final bool isLoading;

  AuthState({this.token, this.user, this.isLoading = false});

  bool get isAuthenticated => token != null;

  String get role {
    final flat = user?['role'] as String?;
    if (flat != null && flat.isNotEmpty) return _normalizeRole(flat);
    final userRole = user?['userRole'];
    if (userRole is Map<String, dynamic>) {
      final name = userRole['name'] as String? ?? '';
      return _normalizeRole(name);
    }
    return 'employee';
  }

  String get subscriptionPlan => user?['subscriptionPlan'] ?? 'Free';

  static String _normalizeRole(String raw) {
    final r = raw.toLowerCase();
    if (r.contains('super')) return 'super_admin';
    if (r.contains('admin')) return 'admin';
    if (r.contains('manager')) return 'manager';
    return 'employee';
  }

  AuthState copyWith({String? token, Map<String, dynamic>? user, bool? isLoading}) {
    return AuthState(
      token: token ?? this.token,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthProvider extends ChangeNotifier {
  final fb_auth.FirebaseAuth _fbAuth = fb_auth.FirebaseAuth.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final String _baseUrl = AppConstants.authUrl;

  AuthState _state = AuthState();
  AuthState get state => _state;

  AuthProvider() {
    _loadToken();
  }

  void _updateState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> _loadToken() async {
    final token = await _storage.read(key: 'token');
    if (token != null) {
      _updateState(_state.copyWith(token: token, isLoading: true));
      try {
        final response = await http.get(
          Uri.parse('$_baseUrl/me'),
          headers: {'Authorization': 'Bearer $token'},
        );
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          _updateState(_state.copyWith(user: data['data'], isLoading: false));
        } else {
          await logout();
        }
      } catch (_) {
        _updateState(_state.copyWith(isLoading: false));
      }
    }
  }

  fb_auth.ConfirmationResult? _webConfirmationResult;

  Future<void> sendOTP(String phone, {
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      if (kIsWeb) {
        _webConfirmationResult = await _fbAuth.signInWithPhoneNumber(phone);
        onCodeSent(_webConfirmationResult!.verificationId);
      } else {
        await _fbAuth.verifyPhoneNumber(
          phoneNumber: phone,
          verificationCompleted: (fb_auth.PhoneAuthCredential credential) async {
            try {
              final userCredential = await _fbAuth.signInWithCredential(credential);
              await userCredential.user?.getIdToken();
            } catch (e) {
              debugPrint("Auto verification failed: $e");
            }
          },
          verificationFailed: (fb_auth.FirebaseAuthException e) {
            onError(e.message ?? 'Verification failed');
          },
          codeSent: (String verificationId, int? resendToken) {
            onCodeSent(verificationId);
          },
          codeAutoRetrievalTimeout: (String verificationId) {},
        );
      }
    } catch (e) {
      onError(e.toString());
    }
  }

  Future<bool> verifyAndLogin(String verificationId, String smsCode, String name, String? role) async {
    _updateState(_state.copyWith(isLoading: true));
    try {
      fb_auth.UserCredential userCredential;
      if (kIsWeb && _webConfirmationResult != null) {
        userCredential = await _webConfirmationResult!.confirm(smsCode);
      } else {
        fb_auth.PhoneAuthCredential credential = fb_auth.PhoneAuthProvider.credential(
          verificationId: verificationId,
          smsCode: smsCode,
        );
        userCredential = await _fbAuth.signInWithCredential(credential);
      }
      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null) throw Exception("Failed to get ID Token");

      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'idToken': idToken, 'name': name, 'role': role ?? 'user'}),
      ).timeout(const Duration(seconds: 10));

      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['success']) {
        final token = responseData['token'];
        await _storage.write(key: 'token', value: token);
        _updateState(_state.copyWith(token: token, user: responseData['data'], isLoading: false));
        return true;
      }
      throw Exception(responseData['message'] ?? 'Login failed');
    } catch (e) {
      _updateState(_state.copyWith(isLoading: false));
      rethrow;
    }
  }

  Future<bool> updateProfile({String? name, String? email}) async {
    if (_state.token == null) return false;

    try {
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/users/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_state.token}',
        },
        body: json.encode({
          if (name != null) 'name': name,
          if (email != null) 'email': email,
        }),
      );

      final data = json.decode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _updateState(_state.copyWith(user: data['data']));
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('UpdateProfile Error: $e');
      return false;
    }
  }

  Future<bool> login(String phone, String name, {String? organizationName}) async {
    _updateState(_state.copyWith(isLoading: true));
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'phone': phone,
          'name': name,
          'organizationName': organizationName,
          'role': organizationName != null ? 'admin' : 'employee'
        }),
      ).timeout(const Duration(seconds: 10));
      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['success']) {
        final token = responseData['token'];
        await _storage.write(key: 'token', value: token);
        _updateState(_state.copyWith(token: token, user: responseData['data'], isLoading: false));
        return true;
      }
      _updateState(_state.copyWith(isLoading: false));
      return false;
    } catch (e) {
      _updateState(_state.copyWith(isLoading: false));
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token');
    await _fbAuth.signOut();
    _updateState(AuthState());
  }

  Future<void> refreshUser() async {
    final token = _state.token;
    if (token == null) return;
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/me'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _updateState(_state.copyWith(user: data['data']));
      }
    } catch (e) {
      debugPrint('RefreshUser Error: $e');
    }
  }

  String get role => _state.role;
  Map<String, dynamic>? get user => _state.user;
  bool get isAuthenticated => _state.isAuthenticated;
  bool get isLoading => _state.isLoading;
  String? get token => _state.token;
}
