import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/date_utils.dart';
import '../../../models/assignment.dart';
import '../../../shared/providers.dart';
import '../application/assignment_providers.dart';

class AssignmentDetailPage extends ConsumerStatefulWidget {
  const AssignmentDetailPage({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  ConsumerState<AssignmentDetailPage> createState() => _AssignmentDetailPageState();
}

class _AssignmentDetailPageState extends ConsumerState<AssignmentDetailPage> {
  bool _isUpdating = false;

  Assignment? _findAssignment(List<Assignment> assignments) {
    for (final assignment in assignments) {
      if (assignment.id == widget.assignmentId) {
        return assignment;
      }
    }
    return null;
  }

  Future<void> _markComplete(Assignment assignment) async {
    if (_isUpdating || assignment.isCompleted) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    setState(() => _isUpdating = true);
    final updated = Assignment(
      id: assignment.id,
      title: assignment.title,
      subject: assignment.subject,
      dueDate: assignment.dueDate,
      priority: assignment.priority,
      status: AssignmentStatus.completed,
      estimatedMinutes: assignment.estimatedMinutes,
      actualFocusMinutes: assignment.actualFocusMinutes,
      createdAt: assignment.createdAt,
    );

    try {
      await ref.read(assignmentRepositoryProvider).saveAssignment(userId, updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Assignment marked complete')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to mark complete: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final assignmentsAsync = ref.watch(assignmentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Assignment Details')),
      body: assignmentsAsync.when(
        data: (assignments) {
          final assignment = _findAssignment(assignments);
          if (assignment == null) {
            return const Center(child: Text('Assignment not found'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InfoTile(label: 'Title', value: assignment.title),
              _InfoTile(label: 'Subject', value: assignment.subject),
              _InfoTile(label: 'Due date', value: formatDate(assignment.dueDate)),
              _InfoTile(label: 'Priority', value: assignment.priority.name),
              _InfoTile(label: 'Status', value: assignment.status.name),
              _InfoTile(label: 'Estimated minutes', value: '${assignment.estimatedMinutes}'),
              _InfoTile(label: 'Actual focus minutes', value: '${assignment.actualFocusMinutes}'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => context.push(
                  '/pomodoro?sourceType=assignment&sourceId=${Uri.encodeComponent(assignment.id)}&title=${Uri.encodeComponent(assignment.title)}&subject=${Uri.encodeComponent(assignment.subject)}&assignmentId=${Uri.encodeComponent(assignment.id)}',
                ),
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Start Focus'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: (_isUpdating || assignment.isCompleted) ? null : () => _markComplete(assignment),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(assignment.isCompleted ? 'Completed' : 'Mark Complete'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
