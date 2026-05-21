import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/firebase_options.dart';
import 'package:task_management_app/services/notification_service.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/locale_provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/providers/engagement_provider.dart';
import 'package:task_management_app/providers/subscription_provider.dart';
import 'package:task_management_app/providers/attendance_provider.dart';
import 'package:task_management_app/providers/report_provider.dart';
import 'package:task_management_app/providers/time_log_provider.dart';
import 'package:task_management_app/providers/comment_provider.dart';
import 'package:task_management_app/providers/subtask_provider.dart';
import 'package:task_management_app/providers/analytics_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:task_management_app/providers/theme_provider.dart';
import 'package:task_management_app/providers/branding_provider.dart';
import 'package:task_management_app/providers/habit_provider.dart';
import 'package:task_management_app/providers/presence_provider.dart';
import 'package:task_management_app/services/offline_cache_service.dart';
import 'package:task_management_app/services/socket_service.dart';
import 'package:task_management_app/screens/login_screen.dart';
import 'package:task_management_app/screens/onboarding_screen.dart';
import 'package:task_management_app/navigation/navigation_wrapper.dart';
import 'package:task_management_app/screens/profile_settings_screen.dart';
import 'package:task_management_app/screens/notification_screen.dart';
import 'package:task_management_app/screens/manager/manager_dashboard_screen.dart';
import 'package:task_management_app/screens/employee/report_submission_screen.dart';
import 'package:task_management_app/screens/subscription_screen.dart';
import 'package:task_management_app/screens/compliance_screen.dart';
import 'package:task_management_app/screens/admin_dashboard_screen.dart';
import 'package:task_management_app/screens/employee/create_task_screen.dart';
import 'package:task_management_app/screens/employee/leaderboard_screen.dart';
import 'package:task_management_app/screens/employee/task_detail_screen.dart';
import 'package:task_management_app/screens/employee/timer_screen.dart';
import 'package:task_management_app/screens/employee/kanban_board_screen.dart';
import 'package:task_management_app/screens/admin/integrations_screen.dart';
import 'package:task_management_app/screens/admin/insights_screen.dart';
import 'package:task_management_app/screens/admin/audit_log_screen.dart';
import 'package:task_management_app/screens/personal/habit_screen.dart';
import 'package:task_management_app/screens/personal/focus_mode_screen.dart';
import 'package:task_management_app/screens/personal/daily_briefing_screen.dart';
import 'package:task_management_app/screens/personal/smart_schedule_screen.dart';
import 'package:task_management_app/screens/personal/growth_lab_screen.dart';
import 'package:task_management_app/screens/personal/knowledge_hub_screen.dart';
import 'package:task_management_app/screens/personal/reward_shop_screen.dart';
import 'package:task_management_app/screens/manager/workload_analytics_screen.dart';
import 'package:task_management_app/screens/manager/asset_gallery_screen.dart';
import 'package:task_management_app/screens/public/public_task_screen.dart';
import 'package:task_management_app/screens/team_chat_screen.dart';
import 'package:task_management_app/screens/notification_settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await OfflineCacheService.init();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    
    // Initialize Notifications
    await NotificationService.initialize();

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          Provider(create: (_) => SocketService()),
          ProxyProvider2<AuthProvider, SocketService, SocketService>(
            update: (_, auth, socket, __) => socket..update(auth.token, auth.user),
          ),
          ChangeNotifierProxyProvider2<AuthProvider, SocketService, TaskProvider>(
            create: (_) => TaskProvider(),
            update: (_, auth, socket, task) => task!
              ..updateToken(auth.token)
              ..updateSocket(socket),
          ),
          ChangeNotifierProxyProvider<AuthProvider, EngagementProvider>(
            create: (_) => EngagementProvider(),
            update: (_, auth, engagement) => engagement!..updateToken(auth.token),
          ),
          ChangeNotifierProxyProvider<AuthProvider, SubscriptionProvider>(
            create: (_) => SubscriptionProvider(),
            update: (_, auth, sub) => sub!..updateToken(auth.token, userPhone: auth.user?['phone']),
          ),
          ChangeNotifierProxyProvider<AuthProvider, AttendanceProvider>(
            create: (_) => AttendanceProvider(),
            update: (_, auth, att) => att!..updateToken(auth.token),
          ),
          ChangeNotifierProxyProvider<AuthProvider, ReportProvider>(
            create: (_) => ReportProvider(),
            update: (_, auth, rep) => rep!..updateToken(auth.token),
          ),
          ChangeNotifierProxyProvider<AuthProvider, TimeLogProvider>(
            create: (_) => TimeLogProvider(),
            update: (_, auth, log) => log!..updateToken(auth.token),
          ),
          ChangeNotifierProxyProvider<AuthProvider, CommentProvider>(
            create: (_) => CommentProvider(),
            update: (_, auth, com) => com!..updateToken(auth.token),
          ),
          ChangeNotifierProxyProvider<AuthProvider, AnalyticsProvider>(
            create: (_) => AnalyticsProvider(),
            update: (_, auth, analytics) => analytics!..updateToken(auth.token),
          ),
          ChangeNotifierProxyProvider<AuthProvider, SubtaskProvider>(
            create: (_) => SubtaskProvider(),
            update: (_, auth, sub) => sub!..updateToken(auth.token),
          ),
          ChangeNotifierProvider(create: (_) => VoiceProvider()..init()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProxyProvider<AuthProvider, HabitProvider>(
            create: (_) => HabitProvider(),
            update: (_, auth, habit) => habit!..updateToken(auth.token),
          ),
          ChangeNotifierProvider(create: (_) => BrandingProvider()),
          ChangeNotifierProvider(create: (_) => PresenceProvider()..init()),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e) {
    debugPrint("Firebase Initialization Error: $e");
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Initialization Error',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'The app failed to start. This is often due to missing Firebase configuration.\n\nError: $e',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context).state;
    final locale = Provider.of<LocaleProvider>(context).locale;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final branding = Provider.of<BrandingProvider>(context);

    return MaterialApp(
      title: 'Antigravity Task Manager',
      locale: locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ] + [AppLocalizations.delegate],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('ta'),
        Locale('te'),
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: branding.primaryColor,
          primary: branding.primaryColor,
        ),
        textTheme: GoogleFonts.outfitTextTheme(),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: branding.primaryColor,
          brightness: Brightness.dark,
          primary: branding.primaryColor,
        ),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
      ),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: auth.isAuthenticated 
            ? const NavigationWrapper() 
            : const OnboardingScreen(),
      onGenerateRoute: (settings) {
        if (settings.name == '/task-detail') {
          final task = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task));
        }
        if (settings.name == '/timer') {
          final task = settings.arguments as Map<String, dynamic>?;
          if (task == null) {
            return MaterialPageRoute(builder: (_) => const Scaffold(body: Center(child: Text('Select a task first'))));
          }
          return MaterialPageRoute(builder: (_) => TimerScreen(task: task));
        }
        if (settings.name != null && settings.name!.startsWith('/public/task/')) {
          final token = settings.name!.split('/').last;
          return MaterialPageRoute(builder: (_) => PublicTaskScreen(shareToken: token));
        }
        return null;
      },
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const NavigationWrapper(),
        '/profile': (context) => const ProfileSettingsScreen(),
        '/notifications': (context) => const NotificationScreen(),
        '/manager-dash': (context) => const ManagerDashboardScreen(),
        '/admin-dash': (context) => const AdminDashboardScreen(),
        '/team-chat': (context) => TeamChatScreen(),
        '/notification-settings': (context) => NotificationSettingsScreen(),
        '/report-submission': (context) => const ReportSubmissionScreen(),
        '/subscriptions': (context) => const SubscriptionScreen(),
        '/compliance': (context) => const ComplianceScreen(),
        '/create-task': (context) => const CreateTaskScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/kanban': (context) => const KanbanBoardScreen(),
        '/integrations': (context) => const IntegrationsScreen(),
        '/insights': (context) => const InsightsScreen(),
        '/audit-logs': (context) => const AuditLogScreen(),
        '/workload-balancing': (context) => const WorkloadAnalyticsScreen(),
        '/assets': (context) => const AssetGalleryScreen(),
        '/habits': (context) => const HabitScreen(),
        '/focus': (context) => const FocusModeScreen(),
        '/daily-briefing': (context) => const DailyBriefingScreen(),
        '/smart-schedule': (context) => const SmartScheduleScreen(),
        '/growth-lab': (context) => const GrowthLabScreen(),
        '/knowledge-hub': (context) => const KnowledgeHubScreen(),
        '/shop': (context) => const RewardShopScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

