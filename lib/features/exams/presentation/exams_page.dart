import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_utils.dart';
import '../../../services/firestore_paths.dart';
import '../../../services/study_session_cleanup.dart';
import '../../../shared/presentation/empty_state.dart';
import '../../../shared/providers.dart';
import '../application/exam_providers.dart';
import '../../study_planner/application/study_session_providers.dart';

class ExamsPage extends ConsumerStatefulWidget {
  const ExamsPage({super.key});

  @override
  ConsumerState<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends ConsumerState<ExamsPage> {
  bool _handledSavedMessage = false;

  Future<void> _refresh() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await cleanupOrphanedStudySessions(ref.read(firestoreProvider), userId);
    ref.invalidate(examsProvider);
    ref.invalidate(studySessionsProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final saved = GoRouterState.of(context).uri.queryParameters['saved'] == '1';

    if (saved && !_handledSavedMessage) {
      _handledSavedMessage = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exam Saved')),
        );
        context.replace('/exams');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final examsAsync = ref.watch(examsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Exams')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/exams/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: examsAsync.when(
          data: (exams) {
            if (exams.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  EmptyState(
                    title: 'No exams yet',
                    message: 'Add exams so the app can generate countdowns and study sessions.',
                    icon: Icons.school_outlined,
                  ),
                ],
              );
            }
            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: exams.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final exam = exams[index];
                return Dismissible(
                key: Key(exam.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Exam'),
                      content: Text('Are you sure you want to delete "${exam.title}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) async {
                  try {
                    final userId = ref.read(currentUserIdProvider);
                    if (userId == null) return;
                    final firestore = ref.read(firestoreProvider);
                    final batch = firestore.batch();

                    batch.delete(firestore.doc(FirestorePaths.exam(userId, exam.id)));

                    final linkedSessions = await firestore
                        .collection(FirestorePaths.studySessions(userId))
                        .where('sourceId', isEqualTo: exam.id)
                        .where('type', isEqualTo: 'exam')
                        .get();

                    for (final doc in linkedSessions.docs) {
                      batch.delete(doc.reference);
                    }

                    final linkedPomodoros = await firestore
                      .collection(FirestorePaths.pomodoroSessions(userId))
                        .where('sourceType', isEqualTo: 'exam')
                        .where('sourceId', isEqualTo: exam.id)
                        .get();

                    for (final doc in linkedPomodoros.docs) {
                      batch.delete(doc.reference);
                    }

                    for (final session in linkedSessions.docs) {
                      final sessionPomodoros = await firestore
                          .collection(FirestorePaths.pomodoroSessions(userId))
                          .where('sourceType', isEqualTo: 'study_session')
                          .where('sourceId', isEqualTo: session.id)
                          .get();
                      for (final pDoc in sessionPomodoros.docs) {
                        batch.delete(pDoc.reference);
                      }
                    }

                    await batch.commit();

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('"${exam.title}" and related sessions deleted')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Delete failed: $e')),
                      );
                    }
                  }
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: ListTile(
                  title: Text(exam.title),
                  subtitle: Text('${exam.subject} • ${formatDate(exam.examDate)}'),
                  trailing: Text('${daysUntil(exam.examDate)} d'),
                ),
                );
              },
            );
          },
          loading: () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 240),
              Center(child: CircularProgressIndicator()),
            ],
          ),
          error: (e, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 240),
              Center(child: Text('Error: $e')),
            ],
          ),
        ),
      ),
    );
  }
}
