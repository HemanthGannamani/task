import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/providers/time_log_provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/locale_provider.dart';
import 'package:task_management_app/providers/attendance_provider.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:task_management_app/utils/constants.dart';

enum VoiceState { idle, listening, processing, speaking, error }

class VoiceProvider extends ChangeNotifier {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  
  VoiceState _state = VoiceState.idle;
  String _lastWords = '';
  String _statusMessage = '';
  bool _isAvailable = false;
  Map<String, VoidCallback>? _commandOverrides;
  
  VoiceState get state => _state;
  String get lastWords => _lastWords;
  String get statusMessage => _statusMessage;
  bool get isListening => _state == VoiceState.listening;

  void registerOverrides(Map<String, VoidCallback> overrides) {
    _commandOverrides = overrides;
  }

  void clearOverrides() {
    _commandOverrides = null;
  }

  Future<void> init() async {
    _isAvailable = await _speech.initialize(
      onStatus: (status) => _handleSpeechStatus(status),
      onError: (error) => _handleSpeechError(error),
    );
    
    await _tts.setLanguage("en-IN");
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    
    notifyListeners();
  }

  void _handleSpeechStatus(String status) {
    if (status == 'done' || status == 'notListening') {
      _state = VoiceState.idle;
    } else if (status == 'listening') {
      _state = VoiceState.listening;
    }
    notifyListeners();
  }

  void _handleSpeechError(dynamic error) {
    _state = VoiceState.error;
    _statusMessage = error.errorMsg;
    notifyListeners();
  }

  Future<void> startListening(BuildContext context) async {
    await _startListeningInternal(context);
  }

  Future<void> startListeningCustom(Function(String) onResult, BuildContext context) async {
    await _startListeningInternal(context, customCallback: onResult);
  }

  Future<void> _startListeningInternal(BuildContext context, {Function(String)? customCallback}) async {
    if (!_isAvailable) {
      await init();
    }
    
    if (_isAvailable) {
      _lastWords = '';
      _statusMessage = 'Listening...';
      _state = VoiceState.listening;
      notifyListeners();

      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      String localeId = "en_IN";
      final langCode = localeProvider.locale?.languageCode ?? 'en';
      if (langCode == 'hi') localeId = "hi_IN";
      if (langCode == 'te') localeId = "te_IN";

      await _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          if (customCallback != null) {
            customCallback(_lastWords);
          }
          if (result.finalResult && customCallback == null) {
            _processCommand(context, _lastWords);
          }
          notifyListeners();
        },
        localeId: localeId,
      );
    }
  }

  Future<void> stopListening() async {
    await _speech.stop();
    _state = VoiceState.idle;
    notifyListeners();
  }

  Future<void> speak(String text, {String? locale, BuildContext? context}) async {
    _state = VoiceState.speaking;
    notifyListeners();

    String ttsLocale = locale ?? "en-IN";
    if (context != null) {
      final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
      final lang = localeProvider.locale?.languageCode ?? 'en';
      if (lang == 'hi') ttsLocale = "hi-IN";
      if (lang == 'te') ttsLocale = "te-IN";
    }

    await _tts.setLanguage(ttsLocale);
    await _tts.speak(text);
    _state = VoiceState.idle;
    notifyListeners();
  }

  void _processCommand(BuildContext context, String rawText) {
    final text = rawText.toLowerCase();
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final timeLogProvider = Provider.of<TimeLogProvider>(context, listen: false);
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final lang = localeProvider.locale?.languageCode ?? 'en';

    _state = VoiceState.processing;
    notifyListeners();

    // Check for context-specific overrides first
    if (_commandOverrides != null) {
      for (var entry in _commandOverrides!.entries) {
        if (text.contains(entry.key.toLowerCase())) {
          entry.value();
          _state = VoiceState.idle;
          notifyListeners();
          return;
        }
      }
    }

    // Navigation Commands
    if (_match(text, [r'go to dashboard', r'home', r'dashboard par jayein', r'dashboard ku vellandi', r'mukhyamaina page'])) {
      Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
      speak(_tr(lang, "Taking you to dashboard", "Dashboard par le ja rahe hain", "Dashboard ku veltunnamu"));
      return;
    }

    if (_match(text, [r'open profile', r'profile dikhayein', r'profile chupinchandi'])) {
      Navigator.pushNamed(context, '/profile');
      speak(_tr(lang, "Opening your profile", "Aapki profile khul rahi hai", "Mee profile terustunnamu"));
      return;
    }

    if (_match(text, [r'open settings', r'settings mein jayein', r'settings ku vellandi'])) {
      Navigator.pushNamed(context, '/settings');
      speak(_tr(lang, "Opening settings", "Settings khul rahi hain", "Settings terustunnamu"));
      return;
    }

    // Task Management
    if (_match(text, [r'create task', r'new task', r'task banayein', r'pani srustinchandi'])) {
      Navigator.pushNamed(context, '/create-task');
      speak(_tr(lang, "Let's create a new task", "Naya task banate hain", "Kotta pani srustinchandi"));
      return;
    }

    final completeTaskMatch = RegExp(r'(?:complete|finish|done).*task(?:\s+(.+))?', caseSensitive: false).firstMatch(text);
    if (completeTaskMatch != null) {
      final taskName = completeTaskMatch.group(1);
      final tasks = taskProvider.state.tasks;
      
      if (tasks.isEmpty) {
        speak(_tr(lang, "You have no active tasks", "Aapke paas koi task nahi hai", "Meeku ye panulu levu"));
        return;
      }
      
      var taskToComplete = tasks.first;
      if (taskName != null && taskName.isNotEmpty) {
        // Try to find a task matching the spoken name
        try {
          taskToComplete = tasks.firstWhere((t) => (t['title'] as String).toLowerCase().contains(taskName.trim().toLowerCase()));
        } catch (e) {
          // Keep the first task if no match
        }
      }
      
      taskProvider.updateTaskStatus(taskToComplete['id'], 'Completed');
      speak(_tr(lang, "Task ${taskToComplete['title']} marked as completed", "Task poora ho gaya", "Pani purtayyindi"));
      return;
    }

    if (_match(text, [r'show my tasks', r'kam dikhayein', r'naa panulu chupinchandi'])) {
      Navigator.pushNamed(context, '/task-list');
      speak(_tr(lang, "Showing your task list", "Aapki task list dikha rahe hain", "Mee panula list chupistunnamu"));
      return;
    }

    // Timer / Attendance
    if (_match(text, [r'punch in', r'login karein', r'punch in cheyyandi', r'attendance lagayein'])) {
      Geolocator.getCurrentPosition().then((position) {
        Provider.of<AttendanceProvider>(context, listen: false).punchIn(position);
      });
      speak(_tr(lang, "You have been punched in for work", "Aapka attendance lag gaya hai", "Mee attendance veyyabadindi"));
      return;
    }

    if (_match(text, [r'punch out', r'logout karein', r'punch out cheyyandi'])) {
      Provider.of<AttendanceProvider>(context, listen: false).punchOut();
      speak(_tr(lang, "Punch out successful. Great job today!", "Punch out ho gaya. Aaj ka kaam accha tha!", "Punch out purtayyindi. Eeroju mee pani bagundi!"));
      return;
    }

    if (_match(text, [r'start timer', r'timer shuru karein', r'timer modalu pettandi'])) {
      final tasks = taskProvider.state.tasks;
      if (tasks.isNotEmpty) {
        timeLogProvider.startTimer(tasks.first['id']);
        speak(_tr(lang, "Timer started", "Timer shuru kar diya hai", "Timer modalu pettamu"));
      } else {
        speak(_tr(lang, "No active tasks to start", "Shuru karne ke liye koi task nahi hai", "Prarambhinchadaniki ye panulu levu"));
      }
      return;
    }

    if (_match(text, [r'stop timer', r'timer rokein', r'timer apandi'])) {
      timeLogProvider.stopTimer();
      speak(_tr(lang, "Timer stopped", "Timer rok diya gaya hai", "Timer apabadindi"));
      return;
    }

    // Reports
    if (_match(text, [r'submit daily report', r'report jama karein', r'report pampandi', r'dwr pampandi'])) {
      Navigator.pushNamed(context, '/report-submission');
      speak(_tr(lang, "Opening report submission", "Report jama karne ki screen", "Report pampandi screen terustunnamu"));
      return;
    }

    // Notifications
    if (_match(text, [r'show alerts', r'notifications dikhayein', r'alerts chupinchandi'])) {
      Navigator.pushNamed(context, '/notifications');
      speak(_tr(lang, "Showing notifications", "Notifications dikha rahe hain", "Notifications chupistunnamu"));
      return;
    }

    // Language Switching
    if (_match(text, [r'speak in english', r'english mein bolein', r'english lo matladandi'])) {
      localeProvider.setLocale(const Locale('en'));
      speak("Switching to English");
      return;
    }
    if (_match(text, [r'speak in hindi', r'hindi mein bolein', r'hindi lo matladandi'])) {
      localeProvider.setLocale(const Locale('hi'));
      speak("Ab main Hindi mein baat karungi", locale: 'hi-IN');
      return;
    }
    if (_match(text, [r'speak in telugu', r'telugu mein bolein', r'telugu lo matladandi'])) {
      localeProvider.setLocale(const Locale('te'));
      speak("Ippudu nenu Telugu lo matladutanu", locale: 'te-IN');
      return;
    }

    // Analytics & Gamification
    if (_match(text, [r'show my performance', r'performance dikhayein', r'naa performance chupinchandi', r'productivity score'])) {
      Navigator.pushNamed(context, '/analytics');
      speak(_tr(lang, "Showing your productivity score and analytics", "Aapka productivity score dikha rahe hain", "Mee productivity score chupistunnamu"));
      return;
    }

    if (_match(text, [r'show my streaks', r'streaks dikhayein', r'streaks chupinchandi', r'consistency'])) {
      speak(_tr(lang, "You have a 5-day streak! Keep it up!", "Aapki 5 din ki streak hai! Jaari rakhein!", "Meeku 5 rola streak undi! Alage konasaginchandi!"));
      return;
    }

    // Monetization
    if (_match(text, [r'show plans', r'upgrade', r'premium plans dikhayein', r'plans chupinchandi'])) {
      Navigator.pushNamed(context, '/subscriptions');
      speak(_tr(lang, "Showing our premium plans", "Hamare premium plans dikha rahe hain", "Ma premium plans chupistunnamu"));
      return;
    }

    // Default: AI Fallback for fully automated natural language understanding
    _callBackendVoiceAI(context, text);
  }

  Future<void> _callBackendVoiceAI(BuildContext context, String text) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/voice/process'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${auth.token}'
        },
        body: jsonEncode({'text': text})
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        final params = data['params'] ?? {};
        final speech = data['confirmationSpeech'];
        final action = data['action'];

        if (speech != null) await speak(speech, context: context);

        switch (action) {
          case 'CREATE_TASK':
            taskProvider.createTask({
              'title': params['title'] ?? 'New Task',
              'priority': params['priority'] ?? 'Medium',
              'status': 'Pending',
              'dueDate': params['dueDate'],
            });
            break;
          case 'OPEN_SCREEN':
            final screen = params['screenName']?.toString().toLowerCase();
            if (screen == 'dashboard') Navigator.pushNamed(context, '/dashboard');
            if (screen == 'profile') Navigator.pushNamed(context, '/profile');
            if (screen == 'habits') Navigator.pushNamed(context, '/habits');
            break;
          case 'MARK_TASK_COMPLETE':
            // Logic to find task by title and mark complete
            break;
        }
      }
    } catch (e) {
      debugPrint('Voice AI Error: $e');
      _state = VoiceState.idle;
      _statusMessage = "Sorry, I couldn't process that.";
      notifyListeners();
    }
  }

  String _tr(String lang, String en, String hi, String te) {
    if (lang == 'hi') return hi;
    if (lang == 'te') return te;
    return en;
  }

  bool _match(String text, List<String> patterns) {
    for (var pattern in patterns) {
      if (RegExp(pattern, caseSensitive: false).hasMatch(text)) return true;
    }
    return false;
  }
}
