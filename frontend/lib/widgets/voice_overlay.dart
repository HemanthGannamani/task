import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:animate_do/animate_do.dart';

class VoiceOverlay extends StatelessWidget {
  final Widget child;

  const VoiceOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          right: 16,
          bottom: 80, // Above bottom navigation
          child: Consumer<VoiceProvider>(
            builder: (context, voice, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (voice.isListening || voice.state == VoiceState.processing)
                    FadeInUp(
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        margin: const Duration(milliseconds: 10).inMilliseconds == 0 ? const EdgeInsets.only(bottom: 12) : const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withAlpha(200),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          voice.lastWords.isEmpty ? 'Say something...' : voice.lastWords,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                    ),
                  GestureDetector(
                    onLongPress: () => voice.startListening(context),
                    onLongPressUp: () => voice.stopListening(),
                    onTap: () {
                      if (voice.isListening) {
                        voice.stopListening();
                      } else {
                        voice.startListening(context);
                      }
                    },
                    child: ZoomIn(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00C853), Color(0xFF25D366)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00C853).withAlpha(100),
                              blurRadius: 10,
                              spreadRadius: voice.isListening ? 15 : 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          voice.isListening ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
