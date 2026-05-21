import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:task_management_app/providers/locale_provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'logout': () async {
          await Provider.of<AuthProvider>(context, listen: false).logout();
          voice.speak("Logging out. Goodbye!");
          if (mounted) {
            Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
          }
        },
        'subscription': () => voice.speak("You are currently on the free plan. Upgrade to Premium for 49 rupees per month."),
        'points': () => voice.speak("You have 450 reward points."),
        'settings': () => Navigator.pushNamed(context, '/profile'),
      });
    });
  }

  @override
  void dispose() {
    Provider.of<VoiceProvider>(context, listen: false).clearOverrides();
    super.dispose();
  }

  void _showLanguageSelectionSheet(BuildContext context, LocaleProvider localeProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('English'),
                  trailing: localeProvider.locale?.languageCode == 'en' ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    localeProvider.setLocale(const Locale('en'));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text('Hindi (हिंदी)'),
                  trailing: localeProvider.locale?.languageCode == 'hi' ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    localeProvider.setLocale(const Locale('hi'));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text('Tamil (தமிழ்)'),
                  trailing: localeProvider.locale?.languageCode == 'ta' ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    localeProvider.setLocale(const Locale('ta'));
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text('Telugu (తెలుగు)'),
                  trailing: localeProvider.locale?.languageCode == 'te' ? const Icon(Icons.check, color: Colors.green) : null,
                  onTap: () {
                    localeProvider.setLocale(const Locale('te'));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final user = authProvider.user;
    final l10n = AppLocalizations.of(context)!;
    final subscriptionPlan = user?['subscriptionPlan'] ?? 'Free';

    final currentLangCode = localeProvider.locale?.languageCode ?? 'en';
    final String currentLangName;
    switch (currentLangCode) {
      case 'hi': currentLangName = 'Hindi (हिंदी)'; break;
      case 'ta': currentLangName = 'Tamil (தமிழ்)'; break;
      case 'te': currentLangName = 'Telugu (తెలుగు)'; break;
      case 'en':
      default:
        currentLangName = 'English';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(radius: 50, backgroundColor: Colors.green, child: Icon(Icons.person, size: 60, color: Colors.white)),
            const SizedBox(height: 16),
            Text(user?['name'] ?? 'User', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(user?['phone'] ?? '+91 XXXXX XXXXX', style: const TextStyle(color: Colors.grey)),
            const Divider(height: 40),
            _buildActionItem(Icons.language, l10n.language, currentLangName, () => _showLanguageSelectionSheet(context, localeProvider)),
            _buildActionItem(Icons.star, l10n.subscription, subscriptionPlan, () => Navigator.pushNamed(context, '/subscriptions')),
            _buildActionItem(Icons.notifications_outlined, l10n.notifications, 'Settings', () => Navigator.pushNamed(context, '/notification-settings')),
            const Divider(height: 40),
            Text(l10n.monetization, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildPlanCard(l10n.free, '0 / ${l10n.month}', l10n.planBasic, subscriptionPlan.toLowerCase() == 'free'),
            const SizedBox(height: 12),
            _buildPlanCard(l10n.premium, '₹49 / ${l10n.month}', l10n.planFull, subscriptionPlan.toLowerCase() == 'premium'),
            const SizedBox(height: 12),
            _buildPlanCard(l10n.business, '₹299 / ${l10n.year}', l10n.planTeam, subscriptionPlan.toLowerCase() == 'business'),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                  await authProvider.logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: Text(l10n.logout.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label, String value, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(color: Colors.grey)),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildPlanCard(String name, String price, String features, bool isCurrent) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCurrent ? Colors.green[50] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isCurrent ? Colors.green : Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text(features, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ],
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
        ],
      ),
    );
  }
}
