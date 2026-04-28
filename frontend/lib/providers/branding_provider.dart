import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

class BrandingProvider extends ChangeNotifier {
  Color _primaryColor = const Color(0xFF00C853);
  String? _logoUrl;
  Map<String, dynamic> _brandSettings = {
    'showLogoInAppBar': true,
    'customFont': 'Outfit'
  };

  Color get primaryColor => _primaryColor;
  String? get logoUrl => _logoUrl;
  Map<String, dynamic> get brandSettings => _brandSettings;

  Future<void> fetchBranding(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/organizations/branding'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        _primaryColor = _parseColor(data['primaryColor']);
        _logoUrl = data['logo'];
        _brandSettings = data['brandSettings'] ?? _brandSettings;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching branding: $e');
    }
  }

  Color _parseColor(String? colorStr) {
    if (colorStr == null) return const Color(0xFF00C853);
    try {
      final hex = colorStr.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF00C853);
    }
  }

  void updateLocalColor(Color color) {
    _primaryColor = color;
    notifyListeners();
  }
}
