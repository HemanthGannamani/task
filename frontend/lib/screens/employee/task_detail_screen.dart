import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/providers/task_provider.dart';
import 'package:task_management_app/providers/comment_provider.dart';
import 'package:task_management_app/providers/subtask_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';
import 'package:task_management_app/screens/chat/task_chat_widget.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/utils/constants.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/services.dart';
import 'package:task_management_app/widgets/premium_paywall_modal.dart';
import 'package:task_management_app/screens/invoice_preview_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Map<String, dynamic> task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isSubmittingComment = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskId = widget.task['id'].toString();
      Provider.of<CommentProvider>(context, listen: false).fetchComments(taskId);
      Provider.of<SubtaskProvider>(context, listen: false).fetchSubtasks(taskId);
      
      // Voice overrides
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'complete': () => _markTaskCompleted(),
        'mark as done': () => _markTaskCompleted(),
        'kaam khatam': () => _markTaskCompleted(),
        'pani poorthaindi': () => _markTaskCompleted(),
        'comment': () => _voiceCommentPrompt(),
      });
    });
  }

  void _markTaskCompleted() async {
    final success = await Provider.of<TaskProvider>(context, listen: false)
        .updateTaskStatus(widget.task['id'], 'Completed');
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task completed!')));
      await _evaluateBadges();
      Navigator.pop(context);
    }
  }

  Future<void> _evaluateBadges() async {
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/engagement/badges/evaluate'),
        headers: {'Authorization': 'Bearer $token'}
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['newBadges'] != null && (data['newBadges'] as List).isNotEmpty) {
          final badges = List<String>.from(data['newBadges']);
          if (mounted) _showBadgeCelebration(badges.first);
        }
      }
    } catch (e) {
      debugPrint('Error evaluating badges: $e');
    }
  }

  void _showBadgeCelebration(String badgeName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Center(
          child: ZoomIn(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(32),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.5), blurRadius: 40, spreadRadius: 10)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🎉', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 16),
                    Text('New Badge Unlocked!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber.shade800)),
                    const SizedBox(height: 8),
                    Text(badgeName, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade600),
                      onPressed: () {
                        Navigator.pop(context); // close dialog
                        Navigator.pop(context); // close task details
                      },
                      child: const Text('Awesome!', style: TextStyle(color: Colors.white)),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  void _voiceCommentPrompt() {
    final voice = Provider.of<VoiceProvider>(context, listen: false);
    voice.speak("What is your comment?", locale: "en-IN").then((_) {
      voice.startListeningCustom((text) {
        _commentController.text = text;
         setState(() {});
      }, context);
    });
  }

  @override
  void dispose() {
    Provider.of<VoiceProvider>(context, listen: false).clearOverrides();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleAddComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isSubmittingComment = true);
    final taskId = widget.task['id'].toString();
    final success = await Provider.of<CommentProvider>(context, listen: false)
        .addComment(taskId, text);

    if (mounted) {
      setState(() => _isSubmittingComment = false);
      if (success) {
        _commentController.clear();
        FocusScope.of(context).unfocus();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add comment')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9), // Slightly off-white for premium feel
      appBar: AppBar(
        title: const Text('Task Details', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => _generateShareLink(),
            tooltip: 'Share with Client',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(widget.task['status']),
            const SizedBox(height: 20),
            Text(widget.task['title'] ?? 'No Title', 
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
            const SizedBox(height: 12),
            _buildSlaBanner(),
            _buildDependencyBanner(),
            const SizedBox(height: 12),
            Text(widget.task['description'] ?? 'No description provided.', 
              style: TextStyle(color: Colors.grey[700], fontSize: 16, height: 1.6)),
            const SizedBox(height: 28),
            
            // Info Cards
            Row(
              children: [
                Expanded(child: _buildInfoCard(Icons.priority_high_rounded, 'Priority', 
                  widget.task['priority'] ?? 'Medium', Colors.orange)),
                const SizedBox(width: 12),
                Expanded(child: _buildInfoCard(Icons.event_note_rounded, 'Due Date', 
                  widget.task['due_date'] ?? widget.task['dueDate'] ?? 'Not set', Colors.blue)),
              ],
            ),
            
            const SizedBox(height: 32),
            const Text('Action Center', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildActionButtons(context),
            
            const SizedBox(height: 32),
            _buildSubtaskSection(),
            
            const SizedBox(height: 32),
            const Text('Communication', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildCommentSection(),
            const SizedBox(height: 20),
            if (Provider.of<AuthProvider>(context, listen: false).role != 'employee' && widget.task['status'] == 'Completed')
              _buildInvoiceButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(String status) {
    final color = status == 'Completed' ? Colors.green : Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1), 
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            status.toUpperCase(),
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildDependencyBanner() {
    if (widget.task['blockingTask'] == null) return const SizedBox.shrink();
    
    final blockingTask = widget.task['blockingTask'];
    if (blockingTask['status'] == 'Completed') return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
        child: Row(
          children: [
            Icon(Icons.block, color: Colors.red.shade700),
            const SizedBox(width: 12),
            Expanded(child: Text('Blocked by: ${blockingTask['title']}', style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }

  Future<void> _generateShareLink() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.state.subscriptionPlan == 'Free') {
      showPremiumPaywall(context, 'Client Portals');
      return;
    }

    try {
      final token = auth.token;
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/tasks/${widget.task['id']}/share'),
        headers: {'Authorization': 'Bearer $token'}
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final shareToken = data['data']['shareToken'];
        
        // Mock Public Portal URL
        final publicUrl = 'https://taskn.app/public/task/$shareToken';
        
        await Clipboard.setData(ClipboardData(text: publicUrl));
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Public link copied to clipboard!'),
              backgroundColor: Colors.green,
            )
          );
        }
      } else {
        throw Exception('Failed to generate link');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error generating public link')),
        );
      }
    }
  }

  Widget _buildInvoiceButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _handleGenerateInvoice,
        icon: const Icon(Icons.receipt_outlined),
        label: const Text('Generate Invoice'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey[900],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Future<void> _handleGenerateInvoice() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.state.subscriptionPlan != 'Business') {
      showPremiumPaywall(context, 'Automated Invoicing');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/invoices/generate/${widget.task['id']}'),
        headers: {'Authorization': 'Bearer ${auth.token}'}
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => InvoicePreviewScreen(invoice: data['data']))
          );
        }
      } else {
        throw Exception('Failed to generate invoice');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error generating invoice')));
      }
    }
  }

  Widget _buildSlaBanner() {
    final dueDateStr = widget.task['due_date'] ?? widget.task['dueDate'];
    final status = widget.task['status'];
    final priority = widget.task['priority'] ?? 'Low';
    
    if (dueDateStr == null || status == 'Completed' || status == 'Archived' || priority == 'Low') {
      return const SizedBox.shrink();
    }

    try {
      final dueDate = DateTime.parse(dueDateStr);
      final now = DateTime.now();
      final diff = dueDate.difference(now);
      
      if (diff.isNegative) {
        // SLA Breached
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
              const SizedBox(width: 12),
              Expanded(child: Text('SLA Breached by ${diff.abs().inHours} hours!', style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold))),
            ],
          ),
        );
      } else if (diff.inHours <= 24) {
        // At Risk
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.shade200)),
          child: Row(
            children: [
              Icon(Icons.timer, color: Colors.orange.shade700),
              const SizedBox(width: 12),
              Expanded(child: Text('SLA Risk: Due in ${diff.inHours}h ${diff.inMinutes % 60}m', style: TextStyle(color: Colors.orange.shade900, fontWeight: FontWeight.bold))),
            ],
          ),
        );
      }
    } catch (_) {}
    
    return const SizedBox.shrink();
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final status = widget.task['status'];
    final isCompleted = status == 'Completed';
    final blockingTask = widget.task['blockingTask'];
    final isBlocked = blockingTask != null && blockingTask['status'] != 'Completed';

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: (isCompleted || isBlocked) ? null : () => Navigator.pushNamed(context, '/timer', arguments: widget.task),
            icon: const Icon(Icons.timer_outlined),
            label: const Text('Track Time'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: (isCompleted || isBlocked) ? null : () async {
              final messenger = ScaffoldMessenger.of(context);
              final navigator = Navigator.of(context);
              final success = await Provider.of<TaskProvider>(context, listen: false)
                  .updateTaskStatus(widget.task['id'], 'Completed');
              if (success && mounted) {
                messenger.showSnackBar(
                  const SnackBar(content: Text('Task marked as completed! Points awarded.')),
                );
                await _evaluateBadges();
              }
            },
            icon: Icon(isCompleted ? Icons.check_circle : Icons.check_circle_outline),
            label: Text(isCompleted ? 'Finished' : 'Complete'),
            style: OutlinedButton.styleFrom(
              foregroundColor: isCompleted ? Colors.green : const Color(0xFF007AFF),
              side: BorderSide(color: isCompleted ? Colors.green : const Color(0xFF007AFF), width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtaskSection() {
    return Consumer<SubtaskProvider>(
      builder: (context, provider, child) {
        final subtasks = provider.getSubtasksForTask(widget.task['id'].toString());
        if (subtasks.isEmpty && !provider.isLoading) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Subtasks', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (provider.isLoading && subtasks.isEmpty)
              const Center(child: CircularProgressIndicator())
            else
              ...subtasks.map((st) => _buildSubtaskItem(st)).toList(),
          ],
        );
      },
    );
  }

  Widget _buildSubtaskItem(Map<String, dynamic> subtask) {
    final bool isDone = subtask['status'] == 'Completed';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Checkbox(
            value: isDone,
            activeColor: Colors.green,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            onChanged: (val) async {
              if (val != null) {
                await Provider.of<SubtaskProvider>(context, listen: false).updateSubtaskStatus(
                  subtask['id'].toString(), 
                  val ? 'Completed' : 'Not Started',
                  widget.task['id'].toString(),
                );
              }
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtask['title'] ?? '',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    color: isDone ? Colors.grey : Colors.black87,
                  ),
                ),
                if (subtask['description'] != null)
                  Text(subtask['description'], style: TextStyle(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection() {
    return Container(
      height: 500,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: TaskChatWidget(taskId: widget.task['id']),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateStr;
    }
  }

  Widget _buildCommentItem(String user, String text, String time) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE8F5E9),
            radius: 18,
            child: Text(user[0].toUpperCase(), 
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(user, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
                    Text(time, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
                  ),
                  child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4, color: Colors.black87)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
