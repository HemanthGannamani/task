import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/analytics_provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/widgets/premium_paywall_modal.dart';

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
      _fetchData();
    });
  }

  Future<void> _fetchData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.state.subscriptionPlan == 'Free') {
      Provider.of<AnalyticsProvider>(context, listen: false).fetchManagerStats();
    } else {
      await Future.wait([
        Provider.of<AnalyticsProvider>(context, listen: false).fetchManagerStats(),
        Provider.of<AnalyticsProvider>(context, listen: false).fetchCapacityMatrix(),
      ]);
    }
    Provider.of<TaskProvider>(context, listen: false).fetchTasks();
  }

  @override
  Widget build(BuildContext context) {
    final analytics = Provider.of<AnalyticsProvider>(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('Team Dashboard', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.webhook),
            onPressed: () => Navigator.pushNamed(context, '/integrations'),
            tooltip: 'App Integrations',
          ),
          IconButton(
            icon: const Icon(Icons.folder_copy_outlined, color: Colors.blueGrey),
            onPressed: () => Navigator.pushNamed(context, '/assets'),
            tooltip: 'Organization Assets',
          ),
          IconButton(
            icon: const Icon(Icons.psychology, color: Colors.indigo),
            onPressed: () => Navigator.pushNamed(context, '/workload-balancing'),
            tooltip: 'Team Intelligence',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _fetchData(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(
              children: [
                _buildSummaryCard(
                  'Active Now',
                  '${analytics.activeUsers}',
                  Icons.people,
                  Colors.green,
                ),
                const SizedBox(width: 16),
                _buildSummaryCard(
                  'Pending',
                  '${analytics.pendingTasks}',
                  Icons.assignment_late,
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 32),

            Text(
              'Team Capacity Heatmap',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildCapacitySection(analytics),
            const SizedBox(height: 32),

            // Team Status List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Team Status',
                  style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: analytics.teamStatus.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final member = analytics.teamStatus[index];
                return _buildMemberCard(member);
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/create-task'),
        label: const Text('Assign Task'),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.black,
      ),
    );
  }

  Widget _buildCapacitySection(AnalyticsProvider analytics) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.state.subscriptionPlan == 'Free') {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.amber.shade200),
        ),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, size: 40, color: Colors.amber),
            const SizedBox(height: 16),
            const Text('Unlock Advanced Insights', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Upgrade to Premium to see live workload distribution and prevent team burnout.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => showPremiumPaywall(context, 'Capacity Heatmap'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              child: const Text('Upgrade Now'),
            ),
          ],
        ),
      );
    }

    if (analytics.capacityMatrix.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(20.0),
        child: CircularProgressIndicator(),
      ));
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: analytics.capacityMatrix.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final member = analytics.capacityMatrix[index];
        final statusColor = member['capacityStatus'] == 'Red' 
            ? Colors.red.shade100 
            : (member['capacityStatus'] == 'Yellow' ? Colors.orange.shade100 : Colors.green.shade100);
        final textColor = member['capacityStatus'] == 'Red' 
            ? Colors.red.shade900 
            : (member['capacityStatus'] == 'Yellow' ? Colors.orange.shade900 : Colors.green.shade900);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: statusColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: textColor.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(member['name'], style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: textColor)),
              Row(
                children: [
                  Text('${member['assignedTasksCount']} Tasks', style: TextStyle(color: textColor, fontSize: 12)),
                  const SizedBox(width: 12),
                  Text('${member['totalEstimatedHours']} hrs', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: textColor)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 16),
            Text(value, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(label, style: GoogleFonts.outfit(fontSize: 14, color: Colors.blueGrey[500])),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final bool isWorking = member['isWorking'] ?? false;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blueGrey[100]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blueGrey[100],
            child: Text(member['name'][0], style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member['name'], style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
                Text(
                  isWorking ? 'Working on: ${member['currentTask']}' : 'Idle',
                  style: TextStyle(color: isWorking ? Colors.green : Colors.blueGrey[400], fontSize: 12),
                ),
              ],
            ),
          ),
          if (isWorking)
            const Icon(Icons.bolt, color: Colors.orange, size: 20),
        ],
      ),
    );
  }
}
