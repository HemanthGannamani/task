import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';

class ComplianceScreen extends StatelessWidget {
  const ComplianceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Privacy & Security', style: GoogleFonts.outfit()),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          const Icon(Icons.security, size: 64, color: Colors.blue),
          const SizedBox(height: 24),
          Text(
            'Your Data, Your Control',
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          const Text(
            'We are committed to protecting your personal information. As part of our compliance with data privacy regulations, you have full control over your account data.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 32),
          ListTile(
            leading: const Icon(Icons.article),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              // Open web link
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Privacy Policy...')));
            },
          ),
          ListTile(
            leading: const Icon(Icons.gavel),
            title: const Text('Terms of Service'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              // Open web link
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Terms of Service...')));
            },
          ),
          const Divider(height: 48),
          Text(
            'Danger Zone',
            style: GoogleFonts.outfit(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Request Account Deletion', style: TextStyle(color: Colors.red)),
            subtitle: const Text('This will anonymize your personal data. Organizational work logs will be retained.'),
            onTap: () => _showDeletionDialog(context),
          ),
        ],
      ),
    );
  }

  void _showDeletionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text(
          'Are you absolutely sure you want to request account deletion? Your personal identifiable information will be permanently anonymized. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Processing account deletion request...')),
              );

              // Perform API call via AuthProvider (or direct http call)
              final auth = Provider.of<AuthProvider>(context, listen: false);
              
              // Simulate API delay, in reality this would call /api/compliance/request-deletion
              await Future.delayed(const Duration(seconds: 2));
              
              if (context.mounted) {
                await auth.logout();
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
            child: const Text('Confirm', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
