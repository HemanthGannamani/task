import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/engagement_provider.dart';
import 'package:task_management_app/providers/locale_provider.dart';
import 'package:task_management_app/providers/theme_provider.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    _nameController.text = user?['name'] ?? '';
    _emailController.text = user?['email'] ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
    );

    if (success && mounted) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final engagement = Provider.of<EngagementProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(l10n.profile, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _isEditing = true),
            )
          else
            IconButton(
              icon: const Icon(Icons.check, color: Colors.green),
              onPressed: _saveProfile,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => engagement.fetchEngagementData(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildProfileHeader(user, engagement),
              const SizedBox(height: 12),
              _buildOrgContext(user),
              const SizedBox(height: 24),
              _buildEditableSection(l10n),
              const SizedBox(height: 24),
              _buildSection(l10n.settings, [
                _buildSettingTile(Icons.language, l10n.language, _buildLanguageDropdown(localeProvider)),
                _buildSettingTile(Icons.dark_mode_outlined, 'Dark Mode', Switch(
                  value: themeProvider.isDarkMode,
                  onChanged: (_) => themeProvider.toggleTheme(),
                  activeColor: const Color(0xFF00C853),
                )),
                _buildSettingTile(Icons.card_membership, l10n.subscription, const Icon(Icons.chevron_right, size: 20), onTap: () => Navigator.pushNamed(context, '/subscriptions')),
                _buildSettingTile(Icons.notifications_outlined, 'Notifications', const Icon(Icons.chevron_right, size: 20), onTap: () => Navigator.pushNamed(context, '/notification-settings')),
              ]),
              const SizedBox(height: 24),
              _buildSection('App Info', [
                _buildSettingTile(Icons.info_outline, 'Version', const Text('1.0.4 Enterprise', style: TextStyle(color: Colors.grey, fontSize: 12))),
                _buildSettingTile(Icons.policy_outlined, 'Privacy Policy', const Icon(Icons.chevron_right, size: 20)),
              ]),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      authProvider.logout();
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                    icon: const Icon(Icons.logout, color: Colors.red),
                    label: Text(l10n.logout, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic>? user, EngagementProvider engagement) {
    final int points = engagement.myStats?['total_points'] ?? 0;
    final String level = (points > 1000) ? 'Diamond' : (points > 500 ? 'Gold' : 'Bronze');

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFF00C853).withValues(alpha: 0.1),
            child: const Icon(Icons.person, size: 40, color: Color(0xFF00C853)),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?['name'] ?? 'User', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(user?['phone'] ?? '', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildSmallBadge('Level: $level', Colors.orange),
                    const SizedBox(width: 8),
                    _buildSmallBadge('$points Pts', Colors.purple),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrgContext(Map<String, dynamic>? user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF1976D2)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.business, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Joined Organization', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                (user?['userOrganization']?['name'] ?? 'Enterprise Profile').toString().toUpperCase(),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditableSection(AppLocalizations l10n) {
    return _buildSection('Personal Details', [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField('Full Name', _nameController, Icons.person_outline),
            const SizedBox(height: 16),
            _buildTextField('Email Address', _emailController, Icons.email_outlined),
          ],
        ),
      ),
    ]);
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      enabled: _isEditing,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        border: _isEditing ? const OutlineInputBorder() : InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, bottom: 8),
          child: Text(title.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingTile(IconData icon, String title, Widget trailing, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, size: 22, color: Colors.grey[700]),
      title: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
      trailing: trailing,
      onTap: onTap,
    );
  }

  Widget _buildLanguageDropdown(LocaleProvider localeProvider) {
    return DropdownButton<String>(
      underline: const SizedBox(),
      value: localeProvider.locale?.languageCode ?? 'en',
      onChanged: (val) => val != null ? localeProvider.setLocale(Locale(val)) : null,
      items: const [
        DropdownMenuItem(value: 'en', child: Text('EN')),
        DropdownMenuItem(value: 'hi', child: Text('HI')),
        DropdownMenuItem(value: 'ta', child: Text('TA')),
        DropdownMenuItem(value: 'te', child: Text('TE')),
      ],
    );
  }

  Widget _buildSmallBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
