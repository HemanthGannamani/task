import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:task_management_app/providers/voice_provider.dart';

class VoiceControlOverlay extends StatelessWidget {
  const VoiceControlOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VoiceProvider>(
      builder: (context, voiceProvider, child) {
        if (voiceProvider.state == VoiceState.idle) {
          return const SizedBox.shrink();
        }

        return Positioned(
          bottom: 100,
          left: 20,
          right: 20,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withOpacity(0.3), width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _buildStatusIcon(voiceProvider.state),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getStatusTitle(voiceProvider.state),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              voiceProvider.lastWords.isEmpty 
                                ? voiceProvider.statusMessage 
                                : voiceProvider.lastWords,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (voiceProvider.isListening)
                        IconButton(
                          icon: const Icon(Icons.stop_circle, color: Colors.red),
                          onPressed: () => voiceProvider.stopListening(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusIcon(VoiceState state) {
    switch (state) {
      case VoiceState.listening:
        return LoadingAnimationWidget.waveDots(
          color: Colors.green,
          size: 40,
        );
      case VoiceState.processing:
        return LoadingAnimationWidget.hexagonDots(
          color: Colors.blue,
          size: 40,
        );
      case VoiceState.speaking:
        return const Icon(Icons.volume_up, color: Colors.orange, size: 40);
      case VoiceState.error:
        return const Icon(Icons.error_outline, color: Colors.red, size: 40);
      default:
        return const Icon(Icons.mic_none, color: Colors.grey, size: 40);
    }
  }

  String _getStatusTitle(VoiceState state) {
    switch (state) {
      case VoiceState.listening:
        return "Listening...";
      case VoiceState.processing:
        return "Processing Command...";
      case VoiceState.speaking:
        return "Antigravity Assistant";
      case VoiceState.error:
        return "Error";
      default:
        return "";
    }
  }
}
