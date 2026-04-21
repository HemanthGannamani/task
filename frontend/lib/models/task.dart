class Task {
  final String id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String? type;
  final DateTime? dueDate;
  final String? assignedTo;
  final String? createdBy;
  final String? attachments;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.type,
    this.dueDate,
    this.assignedTo,
    this.createdBy,
    this.attachments,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      status: json['status'] ?? 'Not Started',
      priority: json['priority'] ?? 'Medium',
      type: json['type'],
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      assignedTo: json['assignedTo'],
      createdBy: json['createdBy'],
      attachments: json['attachments'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'priority': priority,
      'type': type,
      'due_date': dueDate?.toIso8601String(), // Still keeping snake_case for outgoing if needed, but the backend is mostly underscored: true so it expects camel for incoming mapping if using Sequelize. Wait, Sequelize expects snake_case in raw JSON if using underscored: true? No, it expects camelCase in the JS side and maps to snake_case in DB.
      // Actually, if a client sends { last_latitude: 10 }, Sequelize with underscored: true will NOT map it to last_latitude unless it's configured to accept snake_case.
      // Let's stick to camelCase for everything client-server.
      'dueDate': dueDate?.toIso8601String(),
      'assignedTo': assignedTo,
      'createdBy': createdBy,
      'attachments': attachments,
    };
  }
}
