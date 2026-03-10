import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/date_utils.dart';
import '../../../models/user_settings.dart';
import '../../../services/firestore_paths.dart';
import '../../../services/study_session_cleanup.dart';
import '../../../shared/providers.dart';
import '../../../shared/presentation/section_card.dart';
import '../../assignments/application/assignment_providers.dart';
import '../../exams/application/exam_providers.dart';
import '../../study_planner/application/study_session_providers.dart';

final dailyTargetMinutesProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(UserSettings.defaults().dailyStudyTargetMinutes);
  return ref
      .watch(firestoreProvider)
      .doc(FirestorePaths.setting(userId, 'preferences'))
      .snapshots()
      .map((doc) {
    final data = doc.data();
    if (data == null) return UserSettings.defaults().dailyStudyTargetMinutes;
    return UserSettings.fromMap(data).dailyStudyTargetMinutes;
  });
});

final todayFocusMinutesProvider = StreamProvider<int>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(0);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = start.add(const Duration(days: 1));

  return ref
      .watch(firestoreProvider)
      .collection(FirestorePaths.pomodoroSessions(userId))
      .where('completedAt', isGreaterThanOrEqualTo: start)
      .where('completedAt', isLessThan: end)
      .snapshots()
      .map((snapshot) {
    var total = 0;
    for (final doc in snapshot.docs) {
      total += (doc.data()['focusMinutes'] as num?)?.toInt() ?? 0;
    }
    return total;
  });
});

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await cleanupOrphanedStudySessions(ref.read(firestoreProvider), userId);
    ref.invalidate(assignmentsProvider);
    ref.invalidate(examsProvider);
    ref.invalidate(studySessionsProvider);
    ref.invalidate(todayFocusMinutesProvider);
    ref.invalidate(dailyTargetMinutesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Study Planner')),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: const [
            _TodayTargetProgressSection(),
            SizedBox(height: 16),
            _AssignmentsProgressSection(),
            SizedBox(height: 16),
            _UpcomingExamsSection(),
            SizedBox(height: 16),
            _NextStudySessionsSection(),
          ],
        ),
      ),
    );
  }
}

class _TodayTargetProgressSection extends ConsumerWidget {
  const _TodayTargetProgressSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusAsync = ref.watch(todayFocusMinutesProvider);
    final targetAsync = ref.watch(dailyTargetMinutesProvider);

    return targetAsync.when(
      data: (target) {
        return focusAsync.when(
          data: (focused) {
            final safeTarget = target <= 0 ? 1 : target;
            final progress = (focused / safeTarget).clamp(0.0, 1.0);

            return SectionCard(
              title: 'Today target',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 8),
                  Text('$focused / $target min focused today'),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Focus progress error: $e'),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Daily target error: $e'),
    );
  }
}

class _AssignmentsProgressSection extends ConsumerWidget {
  const _AssignmentsProgressSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignmentsAsync = ref.watch(assignmentsProvider);

    return assignmentsAsync.when(
      data: (assignments) {
        final pending = assignments.where((e) => !e.isCompleted).length;
        final completed = assignments.where((e) => e.isCompleted).length;
        final progress = assignments.isEmpty ? 0.0 : completed / assignments.length;

        return SectionCard(
          title: 'Today’s progress',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 8),
              Text('${(progress * 100).round()}% complete • $pending pending tasks'),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Assignments error: $e'),
    );
  }
}

class _UpcomingExamsSection extends ConsumerWidget {
  const _UpcomingExamsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(examsProvider);

    return examsAsync.when(
      data: (exams) => SectionCard(
        title: 'Upcoming exams',
        child: Column(
          children: exams.take(3).map((exam) {
            final remaining = daysUntil(exam.examDate);
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(exam.title),
              subtitle: Text('${exam.subject} • ${formatDate(exam.examDate)}'),
              trailing: Text('$remaining d'),
            );
          }).toList(),
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Exams error: $e'),
    );
  }
}

class _NextStudySessionsSection extends ConsumerWidget {
  const _NextStudySessionsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(studySessionsProvider);

    return sessionsAsync.when(
      data: (sessions) => SectionCard(
        title: 'Next study sessions',
        child: Column(
          children: sessions.take(4).map((session) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(session.title),
              subtitle: Text('${session.subject} • ${formatDate(session.scheduledAt)}'),
              trailing: Text('${session.durationMinutes}m'),
            );
          }).toList(),
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Sessions error: $e'),
    );
  }
}
