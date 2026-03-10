import 'package:cloud_firestore/cloud_firestore.dart';

class Exam {
  final String id;
  final String title;
  final String subject;
  final DateTime examDate;
  final int syllabusUnits;
  final int preparedUnits;
  final DateTime createdAt;

  const Exam({
    required this.id,
    required this.title,
    required this.subject,
    required this.examDate,
    required this.syllabusUnits,
    required this.preparedUnits,
    required this.createdAt,
  });

  factory Exam.fromMap(String id, Map<String, dynamic> map) {
    final examDate = map['examDate'];
    final createdAt = map['createdAt'];
    return Exam(
      id: id,
      title: map['title'] as String? ?? '',
      subject: map['subject'] as String? ?? '',
      examDate: examDate is Timestamp ? examDate.toDate() : DateTime.parse(map['examDate'] as String),
      syllabusUnits: (map['syllabusUnits'] as num?)?.toInt() ?? 0,
      preparedUnits: (map['preparedUnits'] as num?)?.toInt() ?? 0,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.tryParse('${map['createdAt']}') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'subject': subject,
      'examDate': Timestamp.fromDate(examDate),
      'syllabusUnits': syllabusUnits,
      'preparedUnits': preparedUnits,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
