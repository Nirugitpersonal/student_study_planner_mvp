import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/auth_service.dart';

import '../features/assignments/presentation/assignment_detail_page.dart';
import '../features/assignments/presentation/assignment_form_page.dart';
import '../features/assignments/presentation/assignments_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/terms_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/exams/presentation/exam_form_page.dart';
import '../features/exams/presentation/exams_page.dart';
import '../features/pomodoro/presentation/pomodoro_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/study_planner/presentation/study_planner_page.dart';
import '../shared/presentation/main_shell.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final _router = GoRouter(
  initialLocation: '/',
  refreshListenable: _GoRouterRefreshStream(AuthService().authStateChanges()),
  redirect: (context, state) {
    final isLoggedIn = AuthService().currentUser != null;
    final isLoggingIn = state.matchedLocation == '/login';
    final isTermsPage = state.matchedLocation == '/terms';

    if (!isLoggedIn && !isLoggingIn && !isTermsPage) return '/login';
    if (isLoggedIn && isLoggingIn) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/terms',
      builder: (context, state) => const TermsPage(),
    ),
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const DashboardPage()),
        GoRoute(path: '/assignments', builder: (context, state) => const AssignmentsPage()),
        GoRoute(path: '/assignments/new', builder: (context, state) => const AssignmentFormPage()),
        GoRoute(
          path: '/assignments/:id',
          builder: (context, state) => AssignmentDetailPage(
            assignmentId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(path: '/exams', builder: (context, state) => const ExamsPage()),
        GoRoute(path: '/exams/new', builder: (context, state) => const ExamFormPage()),
        GoRoute(path: '/planner', builder: (context, state) => const StudyPlannerPage()),
        GoRoute(
          path: '/pomodoro',
          builder: (context, state) => PomodoroPage(
            sourceType: state.uri.queryParameters['sourceType'],
            sourceId: state.uri.queryParameters['sourceId'],
            sourceTitle: state.uri.queryParameters['title'],
            sourceSubject: state.uri.queryParameters['subject'],
            assignmentId: state.uri.queryParameters['assignmentId'],
          ),
        ),
        GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
      ],
    ),
  ],
);

class StudentStudyPlannerApp extends StatelessWidget {
  const StudentStudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Student Study Planner',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
    );
  }
}
