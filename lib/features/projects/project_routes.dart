import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../tasks/presentation/task_form_screen.dart';
import 'presentation/project_detail_screen.dart';
import 'presentation/project_form_screen.dart';
import 'presentation/project_list_screen.dart';

/// Project and task routes, added to the app router in `app/router.dart`.
/// Paths are built with [AppRoutes]:
///
/// - `/projects` list of projects
/// - `/projects/new` create a project
/// - `/projects/:projectId` a project's tasks
/// - `/projects/:projectId/edit` edit a project
/// - `/projects/:projectId/tasks/new` create a task
/// - `/projects/:projectId/tasks/:taskId` edit a task
final projectRoutes = <RouteBase>[
  GoRoute(
    path: AppRoutes.projects,
    name: AppRoutes.projectsName,
    builder: (context, state) => const ProjectListScreen(),
    routes: [
      GoRoute(
        path: 'new',
        name: AppRoutes.newProjectName,
        builder: (context, state) => const ProjectFormScreen(),
      ),
      GoRoute(
        path: ':projectId',
        name: AppRoutes.projectName,
        builder: (context, state) => ProjectDetailScreen(
          projectId: state.pathParameters['projectId']!,
        ),
        routes: [
          GoRoute(
            path: 'edit',
            name: AppRoutes.editProjectName,
            builder: (context, state) => ProjectFormScreen(
              projectId: state.pathParameters['projectId']!,
            ),
          ),
          GoRoute(
            path: 'tasks/new',
            name: AppRoutes.newTaskName,
            builder: (context, state) => TaskFormScreen(
              projectId: state.pathParameters['projectId']!,
            ),
          ),
          GoRoute(
            path: 'tasks/:taskId',
            name: AppRoutes.taskName,
            builder: (context, state) => TaskFormScreen(
              projectId: state.pathParameters['projectId']!,
              taskId: state.pathParameters['taskId']!,
            ),
          ),
        ],
      ),
    ],
  ),
];
