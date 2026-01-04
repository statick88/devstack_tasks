import 'package:go_router/go_router.dart';

import 'package:devstack_tasks/presentation/pages/main_navigation_page.dart';

enum AppRoute {
  home,
  kanban,
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: AppRoute.home.name,
      builder: (_, __) => const MainNavigationPage(),
    ),
    GoRoute(
      path: '/project/:projectId',
      name: AppRoute.kanban.name,
      builder: (_, state) {
        final projectId = state.pathParameters['projectId'] ?? 'default';
        return MainNavigationPage(projectId: projectId);
      },
    ),
  ],
);
