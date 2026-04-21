import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/widgets/skeleton_loader.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskState = Provider.of<TaskProvider>(context).state;
    final auth = Provider.of<AuthProvider>(context);
    final upcomingTasks = taskState.tasks.where((t) => t['status'] != 'Completed').toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text('My Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF075E54),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => Provider.of<TaskProvider>(context, listen: false).fetchTasks(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSummaryHeader(auth.user?['name'] ?? 'User', upcomingTasks.length),
          Expanded(
            child: taskState.isLoading
                ? ListView.builder(
                    itemCount: 5,
                    itemBuilder: (_, __) => const TaskSkeleton(),
                  )
                : upcomingTasks.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: upcomingTasks.length,
                        itemBuilder: (context, index) {
                          return _buildTaskCard(context, upcomingTasks[index]);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/timer'),
        backgroundColor: const Color(0xFF25D366),
        child: const Icon(Icons.play_arrow, size: 30, color: Colors.white),
      ),
    );
  }

  Widget _buildSummaryHeader(String name, int taskCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF075E54),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hi, $name', style: const TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 4),
          Text(
            taskCount == 0 ? 'No tasks pending today!' : 'You have $taskCount tasks to do today',
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, dynamic task) {
    final DateTime? dueDate = task['due_date'] != null ? DateTime.tryParse(task['due_date'].toString()) : null;
    final String dateStr = dueDate != null ? DateFormat('MMM dd, hh:mm a').format(dueDate) : 'No deadline';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: () => Navigator.pushNamed(context, '/task-detail', arguments: task),
        leading: CircleAvatar(
          backgroundColor: _getPriorityColor(task['priority']).withValues(alpha: 0.1),
          child: Icon(_getPriorityIcon(task['priority']), color: _getPriorityColor(task['priority']), size: 20),
        ),
        title: Text(task['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(task['description'] ?? 'No description', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(dateStr, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                const Spacer(),
                _buildStatusChip(task['status']),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color = Colors.grey;
    if (status == 'In Progress') color = Colors.blue;
    if (status == 'Completed') color = Colors.green;
    if (status == 'Blocked') color = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(status, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Color _getPriorityColor(String? priority) {
    switch (priority) {
      case 'High': return Colors.red;
      case 'Medium': return Colors.orange;
      case 'Low': return Colors.blue;
      default: return Colors.grey;
    }
  }

  IconData _getPriorityIcon(String? priority) {
    switch (priority) {
      case 'High': return Icons.priority_high;
      case 'Medium': return Icons.unfold_more;
      case 'Low': return Icons.keyboard_arrow_down;
      default: return Icons.task;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text('All clear!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
          const Text('Take a break or check back later.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

