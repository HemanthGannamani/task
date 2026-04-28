import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:task_management_app/utils/constants.dart';

class PublicTaskScreen extends StatefulWidget {
  final String shareToken;

  const PublicTaskScreen({super.key, required this.shareToken});

  @override
  State<PublicTaskScreen> createState() => _PublicTaskScreenState();
}

class _PublicTaskScreenState extends State<PublicTaskScreen> {
  Map<String, dynamic>? _task;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPublicTask();
  }

  Future<void> _fetchPublicTask() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/public/task/${widget.shareToken}'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _task = data['data'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _error = 'Invalid or expired share link.';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load task details. Please check your connection.';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _task == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.link_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(_error ?? 'Task not found', style: GoogleFonts.outfit(fontSize: 18, color: Colors.grey[700])),
            ],
          ),
        ),
      );
    }

    final isCompleted = _task!['status'] == 'Completed';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Task Status', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false, // Hide back button for public portal
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800), // Web-friendly constraint
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isCompleted ? Colors.green.shade50 : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: isCompleted ? Colors.green.shade200 : Colors.blue.shade200),
                  ),
                  child: Text(
                    (_task!['status'] as String).toUpperCase(),
                    style: TextStyle(
                      color: isCompleted ? Colors.green.shade700 : Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                Text(
                  _task!['title'] ?? 'No Title',
                  style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                
                Text(
                  _task!['description'] ?? 'No description provided.',
                  style: TextStyle(color: Colors.grey[700], fontSize: 16, height: 1.6),
                ),
                
                const SizedBox(height: 32),
                
                Row(
                  children: [
                    _buildInfoCard(Icons.person, 'Assignee', _task!['assignee']?['name'] ?? 'Unassigned'),
                    const SizedBox(width: 16),
                    _buildInfoCard(Icons.priority_high, 'Priority', _task!['priority'] ?? 'Unknown'),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                if (_task!['subtasks'] != null && (_task!['subtasks'] as List).isNotEmpty) ...[
                  Text('Checklist', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...(_task!['subtasks'] as List).map((st) {
                    final stCompleted = st['status'] == 'Completed';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(stCompleted ? Icons.check_circle : Icons.radio_button_unchecked, 
                            color: stCompleted ? Colors.green : Colors.grey),
                          const SizedBox(width: 12),
                          Text(st['title'], style: TextStyle(
                            fontSize: 16,
                            decoration: stCompleted ? TextDecoration.lineThrough : null,
                            color: stCompleted ? Colors.grey : Colors.black87,
                          )),
                        ],
                      ),
                    );
                  })
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.blueGrey),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
