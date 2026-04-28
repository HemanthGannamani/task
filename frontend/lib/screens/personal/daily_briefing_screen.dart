import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:task_management_app/utils/constants.dart';
import 'package:animate_do/animate_do.dart';

class DailyBriefingScreen extends StatefulWidget {
  const DailyBriefingScreen({super.key});

  @override
  State<DailyBriefingScreen> createState() => _DailyBriefingScreenState();
}

class _DailyBriefingScreenState extends State<DailyBriefingScreen> {
  String? _briefing;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBriefing();
  }

  Future<void> _fetchBriefing() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/ai/daily-briefing'),
        headers: {'Authorization': 'Bearer ${auth.token}'},
      );

      if (response.statusCode == 200) {
        setState(() {
          _briefing = json.decode(response.body)['data']['briefing'];
          _isLoading = false;
        });
        
        // Auto-speak the briefing
        if (_briefing != null) {
          Provider.of<VoiceProvider>(context, listen: false).speak(_briefing!);
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white54),
                ),
              ),
              const SizedBox(height: 40),
              FadeInDown(
                child: Row(
                  children: [
                    const Icon(Icons.wb_sunny, color: Colors.amber, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'MORNING BRIEFING',
                      style: GoogleFonts.outfit(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (_isLoading)
                const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.blue)))
              else
                FadeIn(
                  child: Text(
                    _briefing ?? "Let's make today productive!",
                    style: GoogleFonts.outfit(color: Colors.white, fontSize: 28, height: 1.4, fontWeight: FontWeight.w300),
                  ),
                ),
              const Spacer(),
              FadeInUp(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.blue, size: 32),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('AI Assistant', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            Text('Summarized from your daily goals.', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Let\'s Get Started'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
