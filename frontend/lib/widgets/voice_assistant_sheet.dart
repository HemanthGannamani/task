import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:animate_do/animate_do.dart';

class VoiceAssistantSheet extends StatefulWidget {
  const VoiceAssistantSheet({super.key});

  @override
  State<VoiceAssistantSheet> createState() => _VoiceAssistantSheetState();
}

class _VoiceAssistantSheetState extends State<VoiceAssistantSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<VoiceProvider>(context, listen: false).startListening(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final voice = Provider.of<VoiceProvider>(context);

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            voice.isListening ? 'I am listening...' : (voice.state == VoiceState.processing ? 'Processing...' : 'Voice Assistant'),
            style: GoogleFonts.outfit(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              if (voice.isListening)
                Pulse(
                  infinite: true,
                  child: Container(
                    width: 100, height: 100,
                    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.2), shape: BoxShape.circle),
                  ),
                ),
              Container(
                width: 70, height: 70,
                decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
                child: const Icon(Icons.mic, color: Colors.white, size: 32),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            voice.lastWords.isEmpty ? 'Say something like "Create a task for tomorrow"' : '"${voice.lastWords}"',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontStyle: voice.lastWords.isEmpty ? FontStyle.italic : FontStyle.normal,
            ),
          ),
          const SizedBox(height: 16),
          if (voice.statusMessage.isNotEmpty)
             Text(
              voice.statusMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.blueAccent, fontSize: 14),
            ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
              ),
              if (!voice.isListening)
                ElevatedButton(
                  onPressed: () => voice.startListening(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                  child: const Text('Try Again'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
