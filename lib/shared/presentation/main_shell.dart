import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.child});

  final Widget child;

  int _indexFromLocation(String location) {
    if (location.startsWith('/assignments')) return 1;
    if (location.startsWith('/exams')) return 2;
    if (location.startsWith('/planner')) return 3;
    if (location.startsWith('/pomodoro')) return 4;
    if (location.startsWith('/settings')) return 5;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexFromLocation(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          switch (value) {
            case 0: context.go('/'); break;
            case 1: context.go('/assignments'); break;
            case 2: context.go('/exams'); break;
            case 3: context.go('/planner'); break;
            case 4: context.go('/pomodoro'); break;
            case 5: context.go('/settings'); break;
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.school_outlined), label: 'Exams'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Planner'),
          NavigationDestination(icon: Icon(Icons.timer_outlined), label: 'Timer'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}
