import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/screens/admin_dashboard_screen.dart';
import 'package:task_management_app/screens/employee/dashboard_screen.dart';
import 'package:task_management_app/screens/manager/manager_dashboard_screen.dart';
import 'package:task_management_app/screens/profile_screen.dart';
import 'package:task_management_app/screens/employee/leaderboard_screen.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/widgets/voice_overlay.dart';

class NavigationWrapper extends StatefulWidget {
  const NavigationWrapper({super.key});

  @override
  State<NavigationWrapper> createState() => _NavigationWrapperState();
}

class _NavigationWrapperState extends State<NavigationWrapper> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userRole = authProvider.role; // Now using the helper getter
    final l10n = AppLocalizations.of(context)!;

    final List<Widget> screens = _getScreens(userRole);
    final List<BottomNavigationBarItem> navItems = _getNavItems(userRole, l10n);

    // Safety check if index out of bounds after role change
    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      body: VoiceOverlay(
        child: IndexedStack(
          index: _selectedIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          elevation: 0,
          items: navItems,
        ),
      ),
    );
  }

  List<Widget> _getScreens(String role) {
    switch (role) {
      case 'super_admin':
      case 'admin':
        return [
          const AdminDashboardScreen(),
          const LeaderboardScreen(),
          const ProfileScreen(),
        ];
      case 'manager':
        return [
          const ManagerDashboardScreen(),
          const LeaderboardScreen(),
          const ProfileScreen(),
        ];
      case 'employee':
      default:
        return [
          const DashboardScreen(),
          const LeaderboardScreen(),
          const ProfileScreen(),
        ];
    }
  }

  List<BottomNavigationBarItem> _getItems(String role, AppLocalizations l10n) {
    List<BottomNavigationBarItem> items = [];
    
    // Primary Tab based on role
    items.add(BottomNavigationBarItem(
      icon: const Icon(Icons.dashboard_outlined),
      activeIcon: const Icon(Icons.dashboard),
      label: role == 'admin' ? 'Admin' : (role == 'manager' ? 'Manager' : 'Tasks'),
    ));

    // Common Tabs
    items.add(BottomNavigationBarItem(
      icon: const Icon(Icons.leaderboard_outlined),
      activeIcon: const Icon(Icons.leaderboard),
      label: l10n.leaderboard,
    ));

    items.add(BottomNavigationBarItem(
      icon: const Icon(Icons.person_outline),
      activeIcon: const Icon(Icons.person),
      label: l10n.profile,
    ));

    return items;
  }

  List<BottomNavigationBarItem> _getNavItems(String role, AppLocalizations l10n) {
     return _getItems(role, l10n);
  }
}
