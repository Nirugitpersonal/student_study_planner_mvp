import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/assignment_repository.dart';
import '../repositories/exam_repository.dart';
import '../repositories/firebase_assignment_repository.dart';
import '../repositories/firebase_exam_repository.dart';
import '../repositories/firebase_study_session_repository.dart';
import '../repositories/study_session_repository.dart';
import '../services/auth_service.dart';
import '../services/study_plan_generator.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges();
});
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authServiceProvider).currentUser?.uid;
});

final assignmentRepositoryProvider = Provider<AssignmentRepository>((ref) {
  return FirebaseAssignmentRepository(ref.watch(firestoreProvider));
});

final examRepositoryProvider = Provider<ExamRepository>((ref) {
  return FirebaseExamRepository(ref.watch(firestoreProvider));
});

final studySessionRepositoryProvider = Provider<StudySessionRepository>((ref) {
  return FirebaseStudySessionRepository(ref.watch(firestoreProvider));
});

final studyPlanGeneratorProvider = Provider<StudyPlanGenerator>((ref) => StudyPlanGenerator());
