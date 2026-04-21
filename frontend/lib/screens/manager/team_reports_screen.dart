import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:task_management_app/providers/report_provider.dart';

class TeamReportsScreen extends StatefulWidget {
  const TeamReportsScreen({super.key});

  @override
  State<TeamReportsScreen> createState() => _TeamReportsScreenState();
}

class _TeamReportsScreenState extends State<TeamReportsScreen> {
  List<dynamic> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTeamReports();
  }

  Future<void> _fetchTeamReports() async {
    final reportProvider = Provider.of<ReportProvider>(context, listen: false);
    
    // Using the new endpoint we added to backend
    try {
      final response = await reportProvider.fetchTeamReports(); // I need to add this to provider
      setState(() {
        _reports = response;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Reports', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty 
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final report = _reports[index];
                    return _buildReportCard(report);
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('No reports submitted yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    final user = report['User'] ?? {};
    final date = DateTime.parse(report['date']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: Colors.indigo[50],
          child: Text(user['name']?[0] ?? '?', style: TextStyle(color: Colors.indigo[900], fontWeight: FontWeight.bold)),
        ),
        title: Text(user['name'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(DateFormat('EEE, MMM d').format(date), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(8)),
          child: Text('${report['totalHours']}h', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 8),
                const Text('TASKS WORKED:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(report['tasksWorked'] ?? 'None', style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 12),
                const Text('NOTES:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(report['notes'] ?? 'No notes provided.', style: const TextStyle(fontSize: 14)),
                if (report['issues'] != null && report['issues'].isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('ISSUES:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 4),
                  Text(report['issues'], style: const TextStyle(fontSize: 14, color: Colors.redAccent)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
