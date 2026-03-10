import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/exam.dart';
import '../../../shared/providers.dart';

final examsProvider = StreamProvider<List<Exam>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(examRepositoryProvider).watchExams(userId);
});
