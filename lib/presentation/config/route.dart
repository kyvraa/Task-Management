import 'package:task_management/presentation/pomodoro/page.dart';
import 'package:task_management/presentation/habits/page.dart';
import 'package:task_management/presentation/eisenhower/page.dart';
import 'package:task_management/presentation/kanban/page.dart';
import 'package:task_management/presentation/goals/page.dart';
import 'package:task_management/presentation/notes/page.dart';
import 'package:task_management/presentation/guest.dart';
import 'package:task_management/domain/task/task_actions.dart';
import 'package:task_management/domain/task/task_checklist.dart';
import 'package:task_management/domain/task/task_lifecycle.dart';
import 'package:task_management/domain/task/task_schedule.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/common/components/bottom/bottom.dart';
import 'package:task_management/constant/endpoint.dart';
import 'package:task_management/presentation/analytics/analytics_page.dart';
import 'package:task_management/presentation/calendar/calendar_page.dart';
import 'package:task_management/presentation/profile/profile_page.dart';
import 'package:task_management/presentation/task/pages/task_page.dart';
import 'package:task_management/presentation/task/pages/task_views_page.dart';

/// Builds the navigation shell and task routes.
GoRouter goRouter() {
  return GoRouter(
    initialLocation: pathEndpoint(endpoints: Endpoint.home),
    routes: [
      for (final path in ['/welcome', '/auth'])
        GoRoute(
          path: path,
          builder: (_, __) => GuestPage(welcome: path == '/welcome'),
        ),
      GoRoute(
        path: '/views',
        builder: (_, __) => const TaskViewsPage(),
      ),
      GoRoute(
        path: '/task/:taskId',
        builder: (context, state) => Scaffold(
          appBar: AppBar(title: const Text('Task')),
          body: BlocBuilder<TaskBloc, TaskState>(
            builder: (context, tasks) {
              if (tasks is TaskFailed)
                return const Center(child: Text('Unable to load task'));
              if (tasks is! TaskSuccess)
                return const Center(child: CircularProgressIndicator());
              final matches = tasks.task!.where(
                (task) => task.id == state.pathParameters['taskId'],
              );
              if (matches.isEmpty)
                return const Center(child: Text('Task unavailable'));
              final task = matches.first;
              final schedule = task.effectivePlanned ?? task.effectiveDeadline;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    task.task.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.schedule),
                          title: Text(
                            schedule == null
                                ? 'Dateless'
                                : MaterialLocalizations.of(
                                    context,
                                  ).formatFullDate(schedule.toLocal()),
                          ),
                          subtitle: schedule == null
                              ? null
                              : Text(
                                  TimeOfDay.fromDateTime(schedule.toLocal())
                                      .format(context),
                                ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.flag_outlined),
                          title: Text(task.priority.name),
                        ),
                        ListTile(
                          leading: const Icon(Icons.repeat),
                          title: Text(
                            task.task.recurrence?.name ?? 'Does not repeat',
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.flag_outlined),
                          title: Text('Status: ${task.status.label}'),
                          subtitle: task.metadata.cancelled
                              ? Text(
                                  task.metadata.cancelReason ?? 'Cancelled',
                                )
                              : task.metadata.completedAt == null
                                  ? null
                                  : Text(
                                      'Completed '
                                      '${task.metadata.completedBy ?? 'unknown'} · '
                                      '${task.metadata.completedAt!.toLocal()}',
                                    ),
                        ),
                      ],
                    ),
                  ),
                  if (task.metadata.checklist.isNotEmpty)
                    Card(
                      child: Column(
                        children: [
                          for (final item in task.metadata.checklist)
                            CheckboxListTile(
                              value: item.done,
                              title: Text(
                                item.required ? '${item.title} (required)' : item.title,
                              ),
                              onChanged: (done) {
                                final updated = task.copyWith(
                                  metadata: task.metadata.copyWith(
                                    checklist: toggleChecklistItem(
                                      task.metadata.checklist,
                                      item.id,
                                      done,
                                    ),
                                  ),
                                );
                                context.read<TaskBloc>().add(
                                      UpdateTasksEvemts(update: updated),
                                    );
                              },
                            ),
                        ],
                      ),
                    ),
                  SpaceActions(task.id!),
                  FilledButton.icon(
                    icon: Icon(task.complete ? Icons.undo : Icons.done),
                    label: Text(
                      task.complete ? 'Reopen task' : 'Mark complete',
                    ),
                    onPressed: () {
                      final result = changeStatus(
                        task,
                        task.complete ? TaskStatus.toDo : TaskStatus.done,
                      );
                      if (!result.isSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(result.error!)),
                        );
                        return;
                      }
                      context.read<TaskBloc>().add(
                        UpdateTasksEvemts(update: result.task!),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => BottomNav(
          shellBranch: navigationShell,
          onCreate: (task) =>
              context.read<TaskBloc>().add(AddTasksEvents(task: task)),
        ),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: pathEndpoint(endpoints: Endpoint.home),
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const TaskPage(),
                  transitionsBuilder: (ctx, animation, secondary, child) {
                    const begin = 0.0;
                    const end = 1.0;
                    var tween = Tween(begin: begin, end: end);
                    var opacityAnimation = tween.animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.fastOutSlowIn,
                      ),
                    );
                    return FadeTransition(
                      opacity: opacityAnimation,
                      child: child,
                    );
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: pathEndpoint(endpoints: Endpoint.analytics),
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const AnalyticsPage(),
                  transitionsBuilder: (ctx, animation, secondary, child) {
                    const begin = 0.0;
                    const end = 1.0;
                    var tween = Tween(begin: begin, end: end);
                    var opacityAnimation = tween.animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.fastOutSlowIn,
                      ),
                    );
                    return FadeTransition(
                      opacity: opacityAnimation,
                      child: child,
                    );
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: pathEndpoint(endpoints: Endpoint.calendar),
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const CalendarPage(),
                  transitionsBuilder: (ctx, animation, secondary, child) {
                    const begin = 0.0;
                    const end = 1.0;
                    var tween = Tween(begin: begin, end: end);
                    var opacityAnimation = tween.animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.fastOutSlowIn,
                      ),
                    );
                    return FadeTransition(
                      opacity: opacityAnimation,
                      child: child,
                    );
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: pathEndpoint(endpoints: Endpoint.profile),
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const ProfilePage(),
                  transitionsBuilder: (ctx, animation, secondary, child) {
                    const begin = 0.0;
                    const end = 1.0;
                    var tween = Tween(begin: begin, end: end);
                    var opacityAnimation = tween.animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.fastOutSlowIn,
                      ),
                    );
                    return FadeTransition(
                      opacity: opacityAnimation,
                      child: child,
                    );
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools/focus',
                builder: (_, __) => const PomodoroPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools/habits',
                builder: (_, __) => const HabitsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools/matrix',
                builder: (_, __) => const EisenhowerPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools/kanban',
                builder: (_, __) => const KanbanPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools/goals',
                builder: (_, __) => const GoalsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tools/notes',
                builder: (_, __) => const NotesPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
