import 'package:flutter/material.dart';

import 'package:devstack_tasks/presentation/pages/kanban_board_page.dart';
import 'package:devstack_tasks/presentation/pages/pomodoro_timer_page.dart';
import 'package:devstack_tasks/presentation/pages/profile_page.dart';
import 'package:devstack_tasks/presentation/common/theme/app_colors.dart';

class MainNavigationPage extends StatefulWidget {
  final String? projectId;

  const MainNavigationPage({super.key, this.projectId});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          KanbanBoardPage(projectId: widget.projectId ?? 'default'),
          const PomodoroTimerPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Board',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Pomodoro',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        indicatorColor: AppColors.primary.withValues(alpha: 0.1),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
    );
  }
}
