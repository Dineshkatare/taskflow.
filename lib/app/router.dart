import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/projects/project_routes.dart';
import '../features/welcome/presentation/welcome_page.dart';

/// Route paths and names used across the app.
///
/// Features add their own entries here and a matching [GoRoute] in
/// [routerProvider].
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String welcomeName = 'welcome';

  static const String projects = '/projects';
  static const String projectsName = 'projects';
  static const String newProject = '/projects/new';
  static const String newProjectName = 'newProject';
  static const String projectName = 'project';
  static const String editProjectName = 'editProject';
  static const String newTaskName = 'newTask';
  static const String taskName = 'task';

  static String project(String projectId) => '/projects/$projectId';
  static String editProject(String projectId) => '/projects/$projectId/edit';
  static String newTask(String projectId) => '/projects/$projectId/tasks/new';
  static String task(String projectId, String taskId) =>
      '/projects/$projectId/tasks/$taskId';
}

/// The app's single [GoRouter] instance.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        name: AppRoutes.welcomeName,
        builder: (context, state) => const WelcomePage(),
      ),
      ...projectRoutes,
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
