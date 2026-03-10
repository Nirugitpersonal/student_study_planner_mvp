import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/assignment.dart';
import '../../../shared/providers.dart';

final assignmentsProvider = StreamProvider<List<Assignment>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(assignmentRepositoryProvider).watchAssignments(userId);
});
