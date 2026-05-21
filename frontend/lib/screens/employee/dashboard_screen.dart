import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/providers/engagement_provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:task_management_app/widgets/voice_assistant_sheet.dart';
import 'package:confetti/confetti.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).fetchTasks();
      Provider.of<EngagementProvider>(context, listen: false).fetchEngagementData();
      _checkMorningBriefing();
    });
  }

  void _checkMorningBriefing() {
    // Only show briefing once per day/session
    Navigator.pushNamed(context, '/daily-briefing');
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final engagement = Provider.of<EngagementProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final l10n = AppLocalizations.of(context)!;
    final user = auth.user;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00C853), Color(0xFF2E7D32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 24, bottom: 24, right: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${l10n.hello}, ${user?['name'] ?? 'Worker'}!',
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('EEEE, MMM d').format(DateTime.now()),
                        style: GoogleFonts.outfit(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/team-chat'),
              ),
              IconButton(
                icon: const Icon(Icons.psychology_outlined, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/knowledge-hub'),
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Section
                  Row(
                    children: [
                      _buildStatCard(
                        'Streak',
                        '${engagement.myStats?['streak'] ?? 0}',
                        Icons.local_fire_department,
                        Colors.orange,
                      ),
                      const SizedBox(width: 16),
                      _buildStatCard(
                        'Points',
                        '${engagement.myStats?['points'] ?? 0}',
                        Icons.stars,
                        Colors.amber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Task Summary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Today's Progress",
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.view_kanban_outlined, color: Colors.blueGrey),
                        onPressed: () => Navigator.pushNamed(context, '/kanban'),
                        tooltip: 'Workflow Board',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('To Do', '${taskProvider.state.tasks.where((t) => t['status'] == 'Not Started').length}', Colors.blue),
                        _buildSummaryItem('In Progress', '${taskProvider.state.tasks.where((t) => t['status'] == 'In Progress').length}', Colors.orange),
                        _buildSummaryItem('Done', '${taskProvider.state.tasks.where((t) => t['status'] == 'Completed').length}', Colors.green),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Personal Hub
                  Text(
                    "Personal Hub",
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildPersonalCard(
                        context,
                        'Habits',
                        Icons.auto_awesome,
                        Colors.purple,
                        '/habits',
                      ),
                      const SizedBox(width: 16),
                      _buildPersonalCard(
                        context,
                        'Focus',
                        Icons.timer,
                        Colors.blue,
                        '/focus',
                      ),
                      const SizedBox(width: 16),
                      _buildPersonalCard(
                        context,
                        'Shop',
                        Icons.shopping_bag,
                        Colors.amber,
                        '/shop',
                      ),
                      const SizedBox(width: 16),
                      _buildPersonalCard(
                        context,
                        'Planner',
                        Icons.auto_graph,
                        Colors.indigo,
                        '/smart-schedule',
                      ),
                      const SizedBox(width: 16),
                      _buildPersonalCard(
                        context,
                        'Lab',
                        Icons.rocket_launch,
                        Colors.deepPurple,
                        '/growth-lab',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Task List Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Your Tasks",
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      TextButton(
                        onPressed: () => taskProvider.fetchTasks(),
                        child: const Text('Refresh'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          
          if (taskProvider.state.isLoading)
            const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
          else if (taskProvider.state.tasks.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('No tasks for today. Take a break!')),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = taskProvider.state.tasks[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: _buildTaskCard(context, task),
                  );
                },
                childCount: taskProvider.state.tasks.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
      Align(
        alignment: Alignment.topCenter,
        child: ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
        ),
      ),
    ],
  ),
  floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: () => _showVoiceAssistant(context),
            backgroundColor: Colors.black,
            child: const Icon(Icons.mic, color: Colors.white),
          ),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, '/report-submission'),
            backgroundColor: const Color(0xFF00C853),
            icon: const Icon(Icons.add_task),
            label: const Text('Submit Report'),
          ),
        ],
      ),
    );
  }

  void _showVoiceAssistant(BuildContext context) {
    // We'll implement a bottom sheet for voice assistant
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const VoiceAssistantSheet(),
    );
  }

  Widget _buildPersonalCard(BuildContext context, String label, IconData icon, Color color, String route) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(color: color.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 12),
              Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                Text(label, style: GoogleFonts.outfit(fontSize: 12, color: color.withOpacity(0.8))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String count, Color color) {
    return Column(
      children: [
        Text(count, style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: GoogleFonts.outfit(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildTaskCard(BuildContext context, Map<String, dynamic> task) {
    final String status = task['status'] ?? 'Not Started';
    final Color statusColor = status == 'Completed' 
        ? Colors.green 
        : (status == 'In Progress' ? Colors.orange : Colors.blue);

    return InkWell(
      onTap: () => Navigator.pushNamed(context, '/task-detail', arguments: task),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.blueGrey[100]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    if (status != 'Completed') {
                      Provider.of<TaskProvider>(context, listen: false).updateTaskStatus(task['id'], 'Completed');
                      _confettiController.play();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        if (status == 'Completed') const Icon(Icons.check_circle, size: 14, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(
                          status,
                          style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  task['priority'] ?? 'Medium',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              task['title'] ?? 'Untitled Task',
              style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              task['description'] ?? 'No description',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.timer_outlined, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'Due: ${task['dueDate'] ?? 'Today'}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Spacer(),
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
