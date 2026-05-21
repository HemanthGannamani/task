import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/services/pdf_service.dart';
import 'package:task_management_app/utils/constants.dart';
import 'package:intl/intl.dart';

class ReportSubmissionScreen extends StatefulWidget {
  const ReportSubmissionScreen({super.key});

  @override
  State<ReportSubmissionScreen> createState() => _ReportSubmissionScreenState();
}

class _ReportSubmissionScreenState extends State<ReportSubmissionScreen> {
  final _summaryController = TextEditingController();
  final _issuesController = TextEditingController();
  double _hours = 0.0;
  bool _isSubmitting = false;
  bool _isGeneratingAI = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchTodaySummary();
    });
  }

  Future<void> _fetchTodaySummary() async {
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.get(
        Uri.parse('${AppConstants.reportsUrl}/today-summary'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        if (mounted) {
          setState(() {
            _hours = double.tryParse(data['totalHours'].toString()) ?? 0.0;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching summary: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Daily Work Report', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 32),
            _buildFieldTitle('Summary of Work Done'),
            const SizedBox(height: 8),
            if (_isGeneratingAI)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text('AI is drafting your report...', style: TextStyle(color: Colors.blueGrey, fontStyle: FontStyle.italic)),
                  ],
                ),
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _generateWithAI,
                  icon: const Icon(Icons.auto_awesome, color: Colors.deepPurple, size: 18),
                  label: const Text('Auto-Draft with AI', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                ),
              ),
            _buildTextField(_summaryController, 'E.g. Completed documentation, fixed login bug...', 5),
            const SizedBox(height: 24),
            _buildFieldTitle('Issues or Blockers (If any)'),
            const SizedBox(height: 8),
            _buildTextField(_issuesController, 'E.g. Internet was slow, need clarification on...', 3),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E54),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSubmitting 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text('SUBMIT REPORT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton.icon(
                onPressed: () {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  PdfService.generateDwrPdf({
                    'date': DateFormat('MMM dd, yyyy').format(DateTime.now()),
                    'userName': auth.user?['name'] ?? 'User',
                    'tasks': _summaryController.text,
                    'challenges': _issuesController.text,
                  });
                },
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('PREVIEW & SAVE PDF', style: TextStyle(fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.blueGrey,
                  side: const BorderSide(color: Colors.blueGrey),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer, color: Colors.blue, size: 30),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Logged Hours Today', style: TextStyle(color: Colors.blue, fontSize: 13, fontWeight: FontWeight.w500)),
              Text('$_hours Hours', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87));
  }

  Widget _buildTextField(TextEditingController controller, String hint, int lines) {
    return TextField(
      controller: controller,
      maxLines: lines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        fillColor: Colors.grey[50],
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        suffixIcon: IconButton(
          icon: const Icon(Icons.mic, color: Color(0xFF25D366)),
          onPressed: () {
            final voice = Provider.of<VoiceProvider>(context, listen: false);
            voice.startListeningCustom((text) {
              setState(() => controller.text = text);
            }, context);
          },
        ),
      ),
    );
  }

  Future<void> _generateWithAI() async {
    setState(() => _isGeneratingAI = true);
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      
      // In a real app, you would pass the actual tasks completed today.
      // We pass an empty list here; the AI will draft based on hours.
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/ai/generate-report'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json'
        },
        body: jsonEncode({
          'tasksCompleted': [],
          'hoursLogged': _hours
        })
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        if (mounted && data['reportText'] != null) {
          setState(() {
            _summaryController.text = data['reportText'];
          });
        }
      } else {
        throw Exception('AI failed to generate report');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingAI = false);
      }
    }
  }

  void _submitReport() async {
    if (_summaryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a summary')));
      return;
    }

    setState(() => _isSubmitting = true);
    
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      var request = http.MultipartRequest('POST', Uri.parse(AppConstants.reportsUrl));
      request.headers.addAll({'Authorization': 'Bearer $token'});
      
      request.fields['totalHours'] = _hours.toString();
      request.fields['notes'] = _summaryController.text;
      request.fields['issues'] = _issuesController.text;
      request.fields['tasksWorked'] = 'General'; // Can be populated from summary if needed

      var response = await request.send();

      if (response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Report submitted successfully!'), backgroundColor: Colors.green));
          Navigator.pop(context);
        }
      } else {
        final respStr = await response.stream.bytesToString();
        final message = jsonDecode(respStr)['message'] ?? 'Failed to submit report';
        throw Exception(message);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
