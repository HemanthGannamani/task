import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:task_management_app/providers/auth_provider.dart';
import 'package:task_management_app/services/socket_service.dart';
import 'package:task_management_app/utils/constants.dart';

class TaskChatWidget extends StatefulWidget {
  final int taskId;
  const TaskChatWidget({super.key, required this.taskId});

  @override
  State<TaskChatWidget> createState() => _TaskChatWidgetState();
}

class _TaskChatWidgetState extends State<TaskChatWidget> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  String _typingUser = '';
  
  @override
  void initState() {
    super.initState();
    _fetchHistory();
    _setupSockets();
  }

  void _setupSockets() {
    final socket = SocketService().socket;
    if (socket == null) return;

    socket.emit('join_task_room', widget.taskId);

    socket.on('new_task_message', (data) {
      if (mounted) {
        setState(() {
          _messages.add(Map<String, dynamic>.from(data));
          _scrollToBottom();
        });
      }
    });

    socket.on('user_typing', (data) {
      if (mounted) {
        final isTyping = data['isTyping'] == true;
        setState(() {
          _typingUser = isTyping ? '${data['userName']} is typing...' : '';
        });
      }
    });
  }

  Future<void> _fetchHistory() async {
    try {
      final token = Provider.of<AuthProvider>(context, listen: false).token;
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/chat/task/${widget.taskId}'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'];
        if (mounted) {
          setState(() {
            _messages = List<Map<String, dynamic>>.from(data);
            _isLoading = false;
          });
          _scrollToBottom();
        }
      }
    } catch (e) {
      debugPrint('Error fetching chat history: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final socket = SocketService().socket;
    
    if (socket != null && user != null) {
      socket.emit('send_task_message', {
        'taskId': widget.taskId,
        'userId': user['id'],
        'organizationId': user['organizationId'] ?? user['organization_id'],
        'content': text,
        'senderName': user['name'],
        'senderProfile': user['profileImage'],
      });
      _messageController.clear();
      _handleTyping(false);
    }
  }

  void _handleTyping(bool isTyping) {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final socket = SocketService().socket;
    if (socket != null && user != null) {
      socket.emit('typing', {
        'taskId': widget.taskId,
        'userName': user['name'],
        'isTyping': isTyping
      });
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    final socket = SocketService().socket;
    if (socket != null) {
      socket.emit('leave_task_room', widget.taskId);
      socket.off('new_task_message');
      socket.off('user_typing');
    }
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<AuthProvider>(context, listen: false).user;
    final currentUserId = currentUser?['id'];

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Expanded(
          child: Container(
            color: Colors.grey[50],
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['sender']['id'] == currentUserId;
                
                return _buildMessageBubble(msg, isMe);
              },
            ),
          ),
        ),
        if (_typingUser.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(_typingUser, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontStyle: FontStyle.italic)),
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  onChanged: (val) {
                    _handleTyping(val.isNotEmpty);
                  },
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: const Color(0xFF075E54),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white, size: 20),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg, bool isMe) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.blueGrey,
              child: Text(msg['sender']['name'][0], style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
          if (!isMe) const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? const Color(0xFF075E54) : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(4),
                  bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(16),
                ),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        msg['sender']['name'],
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey[700]),
                      ),
                    ),
                  Text(
                    msg['content'],
                    style: TextStyle(color: isMe ? Colors.white : Colors.black87),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
          if (isMe)
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.blueAccent,
              child: const Icon(Icons.person, color: Colors.white, size: 16),
            ),
        ],
      ),
    );
  }
}
