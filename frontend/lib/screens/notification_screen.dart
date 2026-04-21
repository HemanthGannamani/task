import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_management_app/l10n/app_localizations.dart';
import 'package:task_management_app/providers/notification_provider.dart';
import 'package:task_management_app/providers/voice_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
      
      final voice = Provider.of<VoiceProvider>(context, listen: false);
      voice.registerOverrides({
        'read all': () {
          Provider.of<NotificationProvider>(context, listen: false).markAllAsRead();
          voice.speak("All notifications marked as read.");
        },
        'refresh': () {
          Provider.of<NotificationProvider>(context, listen: false).fetchNotifications();
          voice.speak("Refreshing notifications.");
        },
        'clear': () => voice.speak("Clearing all notifications is not supported yet."),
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
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<NotificationProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () => provider.markAllAsRead(),
            tooltip: 'Mark all as read',
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.notifications.isEmpty
              ? Center(child: Text(l10n.noRankings)) // Reusing 'noRankings' for 'No notifications'
              : RefreshIndicator(
                  onRefresh: () => provider.fetchNotifications(),
                  child: ListView.separated(
                    itemCount: provider.notifications.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = provider.notifications[index];
                      final bool isRead = item['is_read'] ?? false;

                      return ListTile(
                        onTap: () => provider.markAsRead(item['id']),
                        leading: CircleAvatar(
                          backgroundColor: _getIconColor(item['type']!).withValues(alpha: isRead ? 0.3 : 1.0),
                          child: Icon(_getIcon(item['type']!), color: Colors.white, size: 20),
                        ),
                        title: Text(
                          item['title']!, 
                          style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold)
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['message']!),
                            const SizedBox(height: 4),
                            Text(
                              item['createdAt'].toString().substring(0, 10), 
                              style: const TextStyle(fontSize: 12, color: Colors.grey)
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'TASK_ASSIGNED': return Icons.assignment_turned_in;
      case 'COMMENT_ADDED': return Icons.comment;
      case 'SYSTEM': return Icons.info_outline;
      default: return Icons.notifications;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'TASK_ASSIGNED': return Colors.blue;
      case 'COMMENT_ADDED': return Colors.green;
      case 'SYSTEM': return Colors.orange;
      default: return Colors.grey;
    }
  }
}
