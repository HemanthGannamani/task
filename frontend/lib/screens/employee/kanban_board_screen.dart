import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:animate_do/animate_do.dart';

class KanbanBoardScreen extends StatelessWidget {
  const KanbanBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text('Workflow Board', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, _) {
          if (taskProvider.state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = taskProvider.state.tasks;
          final todo = tasks.where((t) => t['status'] == 'Not Started').toList();
          final inProgress = tasks.where((t) => t['status'] == 'In Progress').toList();
          final inReview = tasks.where((t) => t['status'] == 'In Review' || t['status'] == 'Blocked').toList();
          final done = tasks.where((t) => t['status'] == 'Completed').toList();

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildColumn(context, 'To Do', todo, Colors.blueGrey),
                _buildColumn(context, 'In Progress', inProgress, Colors.blue),
                _buildColumn(context, 'Testing/Blocked', inReview, Colors.orange),
                _buildColumn(context, 'Done', done, Colors.green),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildColumn(BuildContext context, String title, List<dynamic> tasks, Color color) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12, height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                title.toUpperCase(),
                style: GoogleFonts.outfit(fontWeight: FontWeight.w900, color: Colors.blueGrey[700], letterSpacing: 1.2, fontSize: 12),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Text('${tasks.length}', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return FadeInUp(
                  delay: Duration(milliseconds: 50 * index),
                  child: _buildTaskCard(context, task),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, dynamic task) {
    final priority = task['priority'] as String? ?? 'medium';
    final title = task['title'] as String? ?? 'Untitled Task';
    final description = task['description'] as String?;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: _getPriorityColor(priority).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(
                  priority.toUpperCase(),
                  style: TextStyle(color: _getPriorityColor(priority), fontWeight: FontWeight.bold, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          if (description != null && description.isNotEmpty)
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
              const SizedBox(width: 4),
              Text('Today', style: TextStyle(color: Colors.grey[500], fontSize: 11)),
              const Spacer(),
              CircleAvatar(radius: 12, backgroundColor: Colors.blueGrey[50], child: const Icon(Icons.person, size: 12, color: Colors.blueGrey)),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      default: return Colors.green;
    }
  }
}
