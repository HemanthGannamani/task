class Report {
  final String id;
  final String userId;
  final DateTime date;
  final String summary;
  final String issues;
  final double totalHours;
  final String? attachments;

  Report({
    required this.id,
    required this.userId,
    required this.date,
    required this.summary,
    required this.issues,
    required this.totalHours,
    this.attachments,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      userId: json['userId'],
      date: DateTime.parse(json['date']),
      summary: json['summary'],
      issues: json['issues'] ?? '',
      totalHours: (json['totalHours'] ?? 0.0).toDouble(),
      attachments: json['attachments'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date.toIso8601String(),
      'summary': summary,
      'issues': issues,
      'totalHours': totalHours,
      'attachments': attachments,
    };
  }
}
