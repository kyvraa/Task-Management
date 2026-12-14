import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remake/presentation/task/bloc/export.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:remake/common/components/bottom/bottom.dart';
import 'package:remake/constant/endpoint.dart';
import 'package:remake/presentation/analytics/analytics_page.dart';
import 'package:remake/presentation/calendar/calendar_page.dart';
import 'package:remake/presentation/profile/profile_page.dart';
import 'package:remake/presentation/task/pages/task_page.dart';


final GlobalKey<NavigatorState> globalKey = GlobalKey();

GoRouter goRouter() {
  return GoRouter(
    navigatorKey: globalKey,
    initialLocation: pathEndpoint(endpoints: Endpoint.home),
    routes: [
      GoRoute(path: '/task/:taskId', builder: (context, state) => Scaffold(
        appBar: AppBar(title: const Text('Task')),
        body: BlocBuilder<TaskBloc, TaskState>(builder: (context, tasks) {
          if (tasks is! TaskSuccess) return const Center(child: CircularProgressIndicator());
          final matches = tasks.task!.where((task) => task.id == state.pathParameters['taskId']);
          if (matches.isEmpty) return const Center(child: Text('Task unavailable'));
          final task = matches.first;
          return ListTile(title: Text(task.task.title), subtitle: Text(task.task.dateTime.toLocal().toString()),
            trailing: Icon(task.complete ? Icons.check_circle : Icons.schedule));
        }))),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            BottomNav(shellBranch: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(routes: <RouteBase>[
            GoRoute(
              path: pathEndpoint(endpoints: Endpoint.home),
              pageBuilder: (context, state) => CustomTransitionPage(
                child: const TaskPage(),
                transitionsBuilder: (ctx, animation, secondary, child) {
                  const begin = 0.0;
                  const end = 1.0;
                  var tween = Tween(begin: begin, end: end);
                  var opacityAnimation = tween.animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.fastOutSlowIn,
                  ));
                  return FadeTransition(
                    opacity: opacityAnimation,
                    child: child,
                  );
                },
              ),
            ),
          ]),
          StatefulShellBranch(routes: <RouteBase>[
            GoRoute(
              path: pathEndpoint(endpoints: Endpoint.analytics),
              pageBuilder: (context, state) => CustomTransitionPage(
                child: const AnalyticsPage(),
                transitionsBuilder: (ctx, animation, secondary, child) {
                  const begin = 0.0;
                  const end = 1.0;
                  var tween = Tween(begin: begin, end: end);
                  var opacityAnimation = tween.animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.fastOutSlowIn,
                  ));
                  return FadeTransition(
                    opacity: opacityAnimation,
                    child: child,
                  );
                },
              ),
            ),
          ]),
          StatefulShellBranch(routes: <RouteBase>[
            GoRoute(
              path: pathEndpoint(endpoints: Endpoint.calendar),
              pageBuilder: (context, state) => CustomTransitionPage(
                child: const CalendarPage(),
                transitionsBuilder: (ctx, animation, secondary, child) {
                  const begin = 0.0;
                  const end = 1.0;
                  var tween = Tween(begin: begin, end: end);
                  var opacityAnimation = tween.animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.fastOutSlowIn,
                  ));
                  return FadeTransition(
                    opacity: opacityAnimation,
                    child: child,
                  );
                },
              ),
            ),
          ]),
            StatefulShellBranch(routes: <RouteBase>[
            GoRoute(
              path: pathEndpoint(endpoints: Endpoint.profile),
              pageBuilder: (context, state) => CustomTransitionPage(
                child: const ProfilePage(),
                transitionsBuilder: (ctx, animation, secondary, child) {
                  const begin = 0.0;
                  const end = 1.0;
                  var tween = Tween(begin: begin, end: end);
                  var opacityAnimation = tween.animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.fastOutSlowIn,
                  ));
                  return FadeTransition(
                    opacity: opacityAnimation,
                    child: child,
                  );
                },
              ),
            ),
          ]),
        ],
      ),
     
    ],
  );
}
