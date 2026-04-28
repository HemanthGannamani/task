import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/utils/constants.dart';

class IntegrationsScreen extends StatefulWidget {
  const IntegrationsScreen({super.key});

  @override
  State<IntegrationsScreen> createState() => _IntegrationsScreenState();
}

class _IntegrationsScreenState extends State<IntegrationsScreen> {
  Map<String, dynamic> _integrations = {};
  bool _isLoading = true;
  bool _isSaving = false;
  String _subscriptionPlan = 'Free';

  @override
  void initState() {
    super.initState();
    _fetchIntegrations();
  }

  Future<void> _fetchIntegrations() async {
    try {
      final user = Provider.of<AuthProvider>(context, listen: false).user;
      _subscriptionPlan = user?['subscriptionPlan'] ?? 'Free';

      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/integrations'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        if (mounted) {
          setState(() {
            _integrations = jsonDecode(response.body)['data'] ?? {};
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error fetching integrations: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveIntegration(String provider, String webhookUrl, bool enabled) async {
    if (_subscriptionPlan == 'Free') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upgrade to Business or Premium to use integrations!')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/integrations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({
          'provider': provider,
          'webhookUrl': webhookUrl,
          'enabled': enabled
        })
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Integration saved successfully!'), backgroundColor: Colors.green),
        );
        _fetchIntegrations();
      } else {
        throw Exception(jsonDecode(response.body)['message'] ?? 'Failed to save');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _testIntegration(String provider) async {
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/integrations/test'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({'provider': provider})
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Test message sent successfully!'), backgroundColor: Colors.green));
      } else {
        throw Exception(jsonDecode(response.body)['message'] ?? 'Test failed');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Test Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  void _showConfigureDialog(String provider, String name, String currentUrl, bool currentEnabled) {
    if (_subscriptionPlan == 'Free') {
      _showUpgradeDialog();
      return;
    }

    final _urlController = TextEditingController(text: currentUrl);
    bool _enabled = currentEnabled;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.webhook, color: Colors.blueAccent),
                  const SizedBox(width: 10),
                  Text('Configure $name'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _urlController,
                    decoration: const InputDecoration(
                      labelText: 'Webhook URL',
                      border: OutlineInputBorder(),
                      hintText: 'https://...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Enable Integration'),
                    value: _enabled,
                    onChanged: (val) => setDialogState(() => _enabled = val),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                if (currentUrl.isNotEmpty && currentEnabled)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _testIntegration(provider);
                    },
                    child: const Text('Send Test', style: TextStyle(color: Colors.blueAccent)),
                  ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _saveIntegration(provider, _urlController.text, _enabled);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF075E54)),
                  child: const Text('Save'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock, color: Colors.amber),
            SizedBox(width: 10),
            Text('Premium Feature'),
          ],
        ),
        content: const Text('Integrations are locked behind the Business and Premium plans. Please upgrade your subscription to unlock this feature.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/subscription');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade700),
            child: const Text('Upgrade Now', style: TextStyle(color: Colors.white)),
          )
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('App Integrations', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_subscriptionPlan == 'Free')
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade200)
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.amber),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'You are currently on the Free plan. Upgrade to unlock powerful integrations.',
                          style: TextStyle(color: Colors.amber.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              const Text('Communication', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 12),
              _buildIntegrationCard(
                'slack',
                'Slack',
                'Receive notifications in your Slack channels when tasks are completed or updated.',
                'assets/icons/slack.png', // Assuming we don't have the asset, we'll use an icon below
                Icons.mark_chat_unread
              ),
              const SizedBox(height: 12),
              _buildIntegrationCard(
                'discord',
                'Discord',
                'Connect task events directly to a Discord webhook.',
                null,
                Icons.discord
              ),
            ],
          ),
          if (_isSaving)
            Container(
              color: Colors.black12,
              child: const Center(child: CircularProgressIndicator()),
            )
        ],
      ),
    );
  }

  Widget _buildIntegrationCard(String id, String title, String desc, String? assetPath, IconData icon) {
    final integrationData = _integrations[id] ?? {};
    final isEnabled = integrationData['enabled'] == true;
    final url = integrationData['webhookUrl'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade50,
          radius: 24,
          child: Icon(icon, color: Colors.blue.shade700, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(desc, style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 8),
              if (isEnabled && url.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(4)),
                  child: Text('Active', style: TextStyle(color: Colors.green.shade700, fontSize: 12, fontWeight: FontWeight.bold)),
                )
            ],
          ),
        ),
        trailing: OutlinedButton(
          onPressed: () => _showConfigureDialog(id, title, url, isEnabled),
          child: Text(url.isEmpty ? 'Connect' : 'Configure'),
        ),
      ),
    );
  }
}
