import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/study_session.dart';
import '../../../shared/providers.dart';

final studySessionsProvider = StreamProvider<List<StudySession>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(studySessionRepositoryProvider).watchSessions(userId);
});
