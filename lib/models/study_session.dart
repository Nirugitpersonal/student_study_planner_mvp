import 'package:cloud_firestore/cloud_firestore.dart';

enum StudySessionStatus { scheduled, completed, skipped }

class StudySession {
  final String id;
  final String title;
  final String subject;
  final DateTime scheduledAt;
  final int durationMinutes;
  final String type;
  final String sourceId;
  final StudySessionStatus status;

  const StudySession({
    required this.id,
    required this.title,
    required this.subject,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.type,
    required this.sourceId,
    required this.status,
  });

  factory StudySession.fromMap(String id, Map<String, dynamic> map) {
    final scheduledAt = map['scheduledAt'];
    return StudySession(
      id: id,
      title: map['title'] as String? ?? '',
      subject: map['subject'] as String? ?? '',
      scheduledAt: scheduledAt is Timestamp ? scheduledAt.toDate() : DateTime.parse(map['scheduledAt'] as String),
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 25,
      type: map['type'] as String? ?? 'study',
      sourceId: map['sourceId'] as String? ?? '',
      status: StudySessionStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? 'scheduled'),
        orElse: () => StudySessionStatus.scheduled,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    final dateKey = '${scheduledAt.year.toString().padLeft(4, '0')}-${scheduledAt.month.toString().padLeft(2, '0')}-${scheduledAt.day.toString().padLeft(2, '0')}';
    return {
      'title': title,
      'subject': subject,
      'scheduledAt': Timestamp.fromDate(scheduledAt),
      'dateKey': dateKey,
      'durationMinutes': durationMinutes,
      'type': type,
      'sourceId': sourceId,
      'status': status.name,
    };
  }
}
