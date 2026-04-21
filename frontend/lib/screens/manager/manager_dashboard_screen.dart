import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/analytics_provider.dart';
import 'package:task_management_app/screens/manager/live_map_screen.dart';
import 'package:task_management_app/screens/manager/team_reports_screen.dart';
import 'package:task_management_app/providers/voice_provider.dart';

class ManagerDashboardScreen extends StatefulWidget {
  const ManagerDashboardScreen({super.key});

  @override
  State<ManagerDashboardScreen> createState() => _ManagerDashboardScreenState();
}

class _ManagerDashboardScreenState extends State<ManagerDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AnalyticsProvider>(context, listen: false).fetchTeamStats();
      
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'efficiency': () => voice.speak("Team efficiency is currently at 85 percent."),
        'delayed': () => voice.speak("There are 3 delayed tasks that need your attention."),
        'tracking': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveMapScreen())),
        'reports': () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeamReportsScreen())),
        'summary': () => voice.speak("You have 12 ongoing tasks and 8 completed today."),
      });
    });
  }

  @override
  void dispose() {
    Provider.of<VoiceProvider>(context, listen: false).clearOverrides();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final analyticsProvider = Provider.of<AnalyticsProvider>(context);
    final stats = analyticsProvider.teamStats;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Manager Console', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.refresh, color: Colors.black), onPressed: () => analyticsProvider.fetchTeamStats()),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => analyticsProvider.fetchTeamStats(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(authProvider.user?['name'] ?? 'Manager'),
              const SizedBox(height: 20),
              _buildMetricSection(stats),
              const SizedBox(height: 24),
              _buildSectionTitle('Quick Insights'),
              const SizedBox(height: 12),
              _buildInsightsGrid(stats),
              const SizedBox(height: 24),
              _buildSectionTitle('Team Management'),
              const SizedBox(height: 12),
              _buildManagementTiles(context),
              const SizedBox(height: 24),
              _buildSectionTitle('Active Performance'),
              const SizedBox(height: 12),
              _buildPerformanceChart(stats),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hello, $name', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('Here is your team overview today.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricSection(Map<String, dynamic>? stats) {
    return Row(
      children: [
        Expanded(child: _buildMetricCard('Team Efficiency', '${stats?['efficiency'] ?? "N/A"}%', Icons.trending_up, Colors.green)),
        const SizedBox(width: 12),
        Expanded(child: _buildMetricCard('Delayed Tasks', '${stats?['delayedTasks'] ?? 0}', Icons.timer_outlined, Colors.red)),
      ],
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInsightsGrid(Map<String, dynamic>? stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 2.2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildSmallInsight('Ongoing', stats?['activeCount']?.toString() ?? '0', Colors.blue),
        _buildSmallInsight('Completed', stats?['completedToday']?.toString() ?? '0', Colors.green),
        _buildSmallInsight('Idle Users', stats?['idleUsers']?.toString() ?? '0', Colors.orange),
        _buildSmallInsight('Total Tasks', stats?['totalTasks']?.toString() ?? '0', Colors.purple),
      ],
    );
  }

  Widget _buildSmallInsight(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildManagementTiles(BuildContext context) {
    return Column(
      children: [
        _buildTile(
          context,
          'Live Tracking',
          'See where your agents are right now',
          Icons.map_outlined,
          Colors.indigo,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiveMapScreen())),
        ),
        const SizedBox(height: 12),
        _buildTile(
          context,
          'Team Daily Reports',
          'Review submitted DWR logs',
          Icons.description_outlined,
          Colors.orange,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TeamReportsScreen())),
        ),
      ],
    );
  }

  Widget _buildTile(BuildContext context, String title, String desc, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(desc, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ]),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceChart(Map<String, dynamic>? stats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          const Text('Team Velocity Index', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 40),
          const Icon(Icons.bar_chart_rounded, size: 100, color: Colors.grey), // Placeholder for actual chart
          const SizedBox(height: 20),
          Text(
            'Team is performing better today (+${stats?['velocity'] ?? "0"}%)',
            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black87));
  }
}
