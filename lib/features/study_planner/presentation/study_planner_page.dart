import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../models/user_settings.dart';
import '../../../services/firestore_paths.dart';
import '../../../shared/providers.dart';
import '../application/study_session_providers.dart';

class StudyPlannerPage extends ConsumerWidget {
  const StudyPlannerPage({super.key});

  Future<void> _generate(WidgetRef ref) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final assignments = await ref.read(assignmentRepositoryProvider).fetchAssignments(userId);
    final exams = await ref.read(examRepositoryProvider).fetchExams(userId);
    final settingsDoc = await ref
      .read(firestoreProvider)
      .doc(FirestorePaths.setting(userId, 'preferences'))
      .get();
    final settings = settingsDoc.data() == null
      ? UserSettings.defaults()
      : UserSettings.fromMap(settingsDoc.data()!);

    final sessions = ref.read(studyPlanGeneratorProvider).generate(
      assignments: assignments,
      exams: exams,
      settings: settings,
    );

    await ref.read(studySessionRepositoryProvider).replaceSessions(userId, sessions);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(studySessionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Planner'),
        actions: [
          IconButton(
            onPressed: () => _generate(ref),
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Generate plan',
          ),
        ],
      ),
      body: sessionsAsync.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
              child: FilledButton.icon(
                onPressed: () => _generate(ref),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate study sessions'),
              ),
            );
          }

          return ListView.separated(
            itemCount: sessions.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final s = sessions[index];
              return ListTile(
                title: Text(s.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${s.subject} • ${s.scheduledAt}'),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => context.push(
                        '/pomodoro?sourceType=study_session&sourceId=${Uri.encodeComponent(s.id)}&title=${Uri.encodeComponent(s.title)}&subject=${Uri.encodeComponent(s.subject)}&assignmentId=${Uri.encodeComponent(s.type == 'assignment' ? s.sourceId : '')}',
                      ),
                      icon: const Icon(Icons.timer_outlined),
                      label: const Text('Start Focus'),
                    ),
                  ],
                ),
                trailing: Text('${s.durationMinutes}m'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
