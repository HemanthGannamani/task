import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/time_log_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';

class TimerScreen extends StatefulWidget {
  final Map<String, dynamic> task;
  const TimerScreen({super.key, required this.task});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Timer? _timer;
  int _seconds = 0;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    // Listen for screen-specific voice commands
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'start': _toggleTimer,
        'stop': _toggleTimer,
        'shuru': _toggleTimer,
        'rokein': _toggleTimer,
        'aapandi': _toggleTimer,
        'modalu': _toggleTimer,
      });
      voice.speak("Timer screen active. You can say Start or Stop.", locale: "en-IN");
    });
  }

  @override
  void dispose() {
    Provider.of<VoiceProvider>(context, listen: false).clearOverrides();
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() async {
    if (_isRunning) {
      // Pause/Stop logic
      setState(() {
        _isRunning = false;
        _timer?.cancel();
      });
    } else {
      // Start/Resume logic
      final success = await Provider.of<TimeLogProvider>(context, listen: false).startLog(widget.task['id']);
      if (success) {
        setState(() {
          _isRunning = true;
          _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
            setState(() => _seconds++);
          });
        });
      }
    }
  }

  String _formatTime(int totalSeconds) {
    int h = totalSeconds ~/ 3600;
    int m = (totalSeconds % 3600) ~/ 60;
    int s = totalSeconds % 60;
    return "${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121B22), // Dark WhatsApp-style background
      appBar: AppBar(
        title: const Text('Task Timer'),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(widget.task['title'] ?? 'Selected Task', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(20)),
              child: Text(widget.task['priority'] ?? 'Medium', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ),
            const SizedBox(height: 60),
            Text(
              _formatTime(_seconds),
              style: const TextStyle(color: Colors.white, fontSize: 72, fontWeight: FontWeight.w200, letterSpacing: 4),
            ),
            const SizedBox(height: 80),
            GestureDetector(
              onTap: _toggleTimer,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: _isRunning ? Colors.red.withValues(alpha: 0.2) : const Color(0xFF25D366).withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: _isRunning ? Colors.red : const Color(0xFF25D366), width: 3),
                ),
                child: Icon(
                  _isRunning ? Icons.pause : Icons.play_arrow,
                  color: _isRunning ? Colors.red : const Color(0xFF25D366),
                  size: 60,
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (!_isRunning && _seconds > 0)
              ElevatedButton(
                onPressed: () {
                  // Final submission would normally call stopLog
                  // For now we just go back as per original design but it's now wired to state
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('SUBMIT TIME', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      ),
    );
  }
}

