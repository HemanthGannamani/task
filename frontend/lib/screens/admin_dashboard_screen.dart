import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/analytics_provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AnalyticsProvider>(context, listen: false).fetchAdminStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final analytics = Provider.of<AnalyticsProvider>(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Enterprise Console', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_outlined, color: Colors.amber),
            tooltip: 'AI Insights',
            onPressed: () => Navigator.pushNamed(context, '/insights'),
          ),
          IconButton(
            icon: const Icon(Icons.workspace_premium, color: Colors.purple),
            tooltip: 'Manage Subscriptions',
            onPressed: () => Navigator.pushNamed(context, '/subscriptions'),
          ),
          IconButton(
            icon: const Icon(Icons.security, color: Colors.blueGrey),
            tooltip: 'Audit Logs',
            onPressed: () => Navigator.pushNamed(context, '/audit-logs'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Stat Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(color: Colors.blueGrey[900]!.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 20)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Revenue (MTD)', style: TextStyle(color: Colors.blueGrey[400], fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('₹ 1,24,500', style: GoogleFonts.outfit(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildMiniHeroStat('Growth', '+12%', Colors.green),
                      const SizedBox(width: 24),
                      _buildMiniHeroStat('Churn', '2.4%', Colors.red),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            Text('Organization Health', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _buildStatTile('Total Users', '${analytics.totalUsers}', Icons.groups, Colors.blue),
                _buildStatTile('Active Subs', '${analytics.activeSubscriptions}', Icons.card_membership, Colors.purple),
                _buildStatTile('Tasks Today', '${analytics.tasksToday}', Icons.checklist, Colors.orange),
                _buildStatTile('Efficiency', '${analytics.globalEfficiency}%', Icons.trending_up, Colors.green),
              ],
            ),
            
            const SizedBox(height: 32),
            Text('Recent Activity', style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Activity List
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.blueGrey[100]!),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: analytics.adminLogs.length,
                separatorBuilder: (context, index) => const Divider(height: 1, indent: 24, endIndent: 24),
                itemBuilder: (context, index) {
                  final log = analytics.adminLogs[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueGrey[50],
                      child: Icon(Icons.history, color: Colors.blueGrey[400], size: 20),
                    ),
                    title: Text(log['action'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: Text(log['time'], style: TextStyle(color: Colors.blueGrey[400], fontSize: 12)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniHeroStat(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: TextStyle(color: Colors.blueGrey[500], fontSize: 12)),
      ],
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.blueGrey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: Colors.blueGrey[500], fontSize: 12)),
        ],
      ),
    );
  }
}
