import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_paths.dart';

Future<int> cleanupOrphanedStudySessions(FirebaseFirestore firestore, String userId) async {
  final assignmentsFuture = firestore.collection(FirestorePaths.assignments(userId)).get();
  final examsFuture = firestore.collection(FirestorePaths.exams(userId)).get();
  final sessionsFuture = firestore.collection(FirestorePaths.studySessions(userId)).get();
  final pomodoroFuture = firestore.collection(FirestorePaths.pomodoroSessions(userId)).get();

  final assignments = await assignmentsFuture;
  final exams = await examsFuture;
  final sessions = await sessionsFuture;
  final pomodoros = await pomodoroFuture;

  final assignmentIds = assignments.docs.map((d) => d.id).toSet();
  final examIds = exams.docs.map((d) => d.id).toSet();
  final validStudySessionIds = <String>{};
  final orphanStudySessionIds = <String>{};

  final batch = firestore.batch();
  var deleted = 0;

  for (final doc in sessions.docs) {
    final data = doc.data();
    final type = (data['type'] as String?) ?? '';
    final sourceId = (data['sourceId'] as String?) ?? '';

    final orphanAssignment = type == 'assignment' && sourceId.isNotEmpty && !assignmentIds.contains(sourceId);
    final orphanExam = type == 'exam' && sourceId.isNotEmpty && !examIds.contains(sourceId);

    if (orphanAssignment || orphanExam) {
      batch.delete(doc.reference);
      deleted += 1;
      orphanStudySessionIds.add(doc.id);
    } else {
      validStudySessionIds.add(doc.id);
    }
  }

  for (final doc in pomodoros.docs) {
    final data = doc.data();
    final sourceType = (data['sourceType'] as String?) ?? '';
    final sourceId = (data['sourceId'] as String?) ?? '';

    final orphanAssignmentPomodoro =
        sourceType == 'assignment' && sourceId.isNotEmpty && !assignmentIds.contains(sourceId);
    final orphanExamPomodoro = sourceType == 'exam' && sourceId.isNotEmpty && !examIds.contains(sourceId);
    final orphanStudySessionPomodoro =
        sourceType == 'study_session' &&
        sourceId.isNotEmpty &&
        (!validStudySessionIds.contains(sourceId) || orphanStudySessionIds.contains(sourceId));

    if (orphanAssignmentPomodoro || orphanExamPomodoro || orphanStudySessionPomodoro) {
      batch.delete(doc.reference);
      deleted += 1;
    }
  }

  if (deleted > 0) {
    await batch.commit();
  }

  return deleted;
}
