import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_utils.dart';
import '../../../models/assignment.dart';
import '../../../services/firestore_paths.dart';
import '../../../services/study_session_cleanup.dart';
import '../../../shared/presentation/empty_state.dart';
import '../../../shared/providers.dart';
import '../application/assignment_providers.dart';
import '../../study_planner/application/study_session_providers.dart';

class AssignmentsPage extends ConsumerStatefulWidget {
  const AssignmentsPage({super.key});

  @override
  ConsumerState<AssignmentsPage> createState() => _AssignmentsPageState();
}

class _AssignmentsPageState extends ConsumerState<AssignmentsPage> {
  final Set<String> _updatingAssignmentIds = <String>{};

  Future<void> _refresh() async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    await cleanupOrphanedStudySessions(ref.read(firestoreProvider), userId);
    ref.invalidate(assignmentsProvider);
    ref.invalidate(studySessionsProvider);
  }

  Future<void> _setCompleted(Assignment assignment, bool completed) async {
    if (_updatingAssignmentIds.contains(assignment.id)) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    setState(() => _updatingAssignmentIds.add(assignment.id));

    final updated = Assignment(
      id: assignment.id,
      title: assignment.title,
      subject: assignment.subject,
      dueDate: assignment.dueDate,
      priority: assignment.priority,
      status: completed ? AssignmentStatus.completed : AssignmentStatus.pending,
      estimatedMinutes: assignment.estimatedMinutes,
      actualFocusMinutes: assignment.actualFocusMinutes,
      createdAt: assignment.createdAt,
    );

    try {
      await ref.read(assignmentRepositoryProvider).saveAssignment(userId, updated);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to update task: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updatingAssignmentIds.remove(assignment.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignmentsAsync = ref.watch(assignmentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/assignments/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: assignmentsAsync.when(
          data: (assignments) {
            if (assignments.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  EmptyState(
                    title: 'No assignments yet',
                    message: 'Add your first task to start planning your study schedule.',
                  ),
                ],
              );
            }

            return ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: assignments.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = assignments[index];
                final isUpdating = _updatingAssignmentIds.contains(item.id);
                return Dismissible(
                key: Key(item.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Assignment'),
                      content: Text('Are you sure you want to delete "${item.title}"?'),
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

                    batch.delete(firestore.doc(FirestorePaths.assignment(userId, item.id)));

                    final linkedSessions = await firestore
                        .collection(FirestorePaths.studySessions(userId))
                        .where('sourceId', isEqualTo: item.id)
                        .where('type', isEqualTo: 'assignment')
                        .get();

                    for (final doc in linkedSessions.docs) {
                      batch.delete(doc.reference);
                    }

                    final linkedPomodoros = await firestore
                      .collection(FirestorePaths.pomodoroSessions(userId))
                        .where('sourceType', isEqualTo: 'assignment')
                        .where('sourceId', isEqualTo: item.id)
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
                        SnackBar(content: Text('"${item.title}" and related sessions deleted')),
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
                  onTap: () => context.push('/assignments/${item.id}'),
                  leading: Checkbox(
                    value: item.isCompleted,
                    onChanged: isUpdating
                        ? null
                        : (value) {
                            if (value == null) return;
                            _setCompleted(item, value);
                          },
                  ),
                  title: Text(
                    item.title,
                    style: item.isCompleted
                        ? const TextStyle(decoration: TextDecoration.lineThrough)
                        : null,
                  ),
                  subtitle: Text('${item.subject} • due ${formatDate(item.dueDate)}'),
                  trailing: isUpdating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Chip(label: Text(item.priority.name)),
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
