import '../core/utils/id_generator.dart';
import '../models/assignment.dart';
import '../models/exam.dart';
import '../models/study_session.dart';
import '../models/user_settings.dart';

class StudyPlanGenerator {
  static const int _sessionMinutes = 50;

  List<StudySession> generate({
    required List<Assignment> assignments,
    required List<Exam> exams,
    required UserSettings settings,
  }) {
    final now = DateTime.now();
    final sessions = <StudySession>[];
    DateTime cursor = DateTime(now.year, now.month, now.day, settings.preferredStudyStartHour);
    int usedTodayMinutes = 0;

    final pendingAssignments = assignments.where((a) => a.status == AssignmentStatus.pending).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final upcomingExams = exams.toList()..sort((a, b) => a.examDate.compareTo(b.examDate));

    for (final assignment in pendingAssignments.take(5)) {
      final chunks = (assignment.estimatedMinutes / _sessionMinutes).ceil();
      for (int i = 0; i < chunks; i++) {
        if (usedTodayMinutes + _sessionMinutes > settings.dailyStudyTargetMinutes) {
          cursor = _startOfNextDay(cursor, settings);
          usedTodayMinutes = 0;
        }

        sessions.add(
          StudySession(
            id: newId(),
            title: '${assignment.title} • Part ${i + 1}',
            subject: assignment.subject,
            scheduledAt: cursor,
            durationMinutes: _sessionMinutes,
            type: 'assignment',
            sourceId: assignment.id,
            status: StudySessionStatus.scheduled,
          ),
        );
        usedTodayMinutes += _sessionMinutes;
        cursor = _nextSlot(cursor, settings);
      }
    }

    for (final exam in upcomingExams.take(3)) {
      final remainingUnits = (exam.syllabusUnits - exam.preparedUnits).clamp(0, 999);
      for (int unit = 0; unit < remainingUnits; unit++) {
        if (usedTodayMinutes + _sessionMinutes > settings.dailyStudyTargetMinutes) {
          cursor = _startOfNextDay(cursor, settings);
          usedTodayMinutes = 0;
        }

        sessions.add(
          StudySession(
            id: newId(),
            title: '${exam.title} • Unit ${unit + 1}',
            subject: exam.subject,
            scheduledAt: cursor,
            durationMinutes: _sessionMinutes,
            type: 'exam',
            sourceId: exam.id,
            status: StudySessionStatus.scheduled,
          ),
        );
        usedTodayMinutes += _sessionMinutes;
        cursor = _nextSlot(cursor, settings);
      }
    }

    return sessions.take(12).toList();
  }

  DateTime _nextSlot(DateTime current, UserSettings settings) {
    final next = current.add(const Duration(hours: 1));
    if (next.hour >= settings.preferredStudyEndHour) {
      return _startOfNextDay(next, settings);
    }
    return next;
  }

  DateTime _startOfNextDay(DateTime from, UserSettings settings) {
    final nextDay = from.add(const Duration(days: 1));
    return DateTime(nextDay.year, nextDay.month, nextDay.day, settings.preferredStudyStartHour);
  }
}
