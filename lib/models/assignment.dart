import 'package:cloud_firestore/cloud_firestore.dart';

enum AssignmentPriority { low, medium, high }
enum AssignmentStatus { pending, completed }

class Assignment {
  final String id;
  final String title;
  final String subject;
  final DateTime dueDate;
  final AssignmentPriority priority;
  final AssignmentStatus status;
  final int estimatedMinutes;
  final int actualFocusMinutes;
  final DateTime createdAt;

  const Assignment({
    required this.id,
    required this.title,
    required this.subject,
    required this.dueDate,
    required this.priority,
    required this.status,
    required this.estimatedMinutes,
    required this.actualFocusMinutes,
    required this.createdAt,
  });

  bool get isCompleted => status == AssignmentStatus.completed;

  factory Assignment.fromMap(String id, Map<String, dynamic> map) {
    final due = map['dueDate'];
    final created = map['createdAt'];
    return Assignment(
      id: id,
      title: map['title'] as String? ?? '',
      subject: map['subject'] as String? ?? '',
      dueDate: due is Timestamp ? due.toDate() : DateTime.parse(map['dueDate'] as String),
      priority: AssignmentPriority.values.firstWhere(
        (e) => e.name == (map['priority'] as String? ?? 'medium'),
        orElse: () => AssignmentPriority.medium,
      ),
      status: AssignmentStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'pending'),
        orElse: () => AssignmentStatus.pending,
      ),
      estimatedMinutes: (map['estimatedMinutes'] as num?)?.toInt() ?? 60,
      actualFocusMinutes: (map['actualFocusMinutes'] as num?)?.toInt() ?? 0,
      createdAt: created is Timestamp ? created.toDate() : DateTime.tryParse('${map['createdAt']}') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority.name,
      'status': status.name,
      'estimatedMinutes': estimatedMinutes,
      'actualFocusMinutes': actualFocusMinutes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
