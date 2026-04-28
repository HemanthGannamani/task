import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/utils/constants.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  Map<String, dynamic> _prefs = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPrefs();
  }

  Future<void> _fetchPrefs() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/notification-preferences'),
        headers: {'Authorization': 'Bearer ${auth.token}'},
      );
      if (response.statusCode == 200) {
        setState(() {
          _prefs = json.decode(response.body)['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePref(String key, bool value) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() => _prefs[key] = value);
    try {
      await http.put(
        Uri.parse('${AppConstants.baseUrl}/notification-preferences'),
        headers: {
          'Authorization': 'Bearer ${auth.token}',
          'Content-Type': 'application/json'
        },
        body: json.encode({key: value}),
      );
    } catch (e) {
      debugPrint('Update Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Notification Alerts', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                _buildSection('Channels'),
                _buildSwitchTile('Push Notifications', 'pushAlerts'),
                _buildSwitchTile('Email Alerts', 'emailAlerts'),
                const SizedBox(height: 32),
                _buildSection('Event Alerts'),
                _buildSwitchTile('Task Assigned', 'taskAssigned'),
                _buildSwitchTile('High Priority Tasks', 'highPriority'),
                _buildSwitchTile('Mentions', 'mentions'),
              ],
            ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.2, fontSize: 12),
      ),
    );
  }

  Widget _buildSwitchTile(String title, String key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        value: _prefs[key] ?? true,
        activeColor: Colors.blue,
        onChanged: (val) => _updatePref(key, val),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
