import 'package:task_management/presentation/pomodoro/page.dart';
import 'package:task_management/presentation/habits/page.dart';
import 'package:task_management/presentation/eisenhower/page.dart';
import 'package:task_management/presentation/kanban/page.dart';
import 'package:task_management/presentation/goals/page.dart';
import 'package:task_management/presentation/notes/page.dart';
import 'package:task_management/presentation/guest.dart';
import 'package:task_management/presentation/start/guest_welcome_page.dart';
import 'package:task_management/presentation/start/language_page.dart';
import 'package:task_management/presentation/start/login_page.dart';
import 'package:task_management/presentation/start/onboarding_page.dart';
import 'package:task_management/presentation/start/password_recovery_page.dart';
import 'package:task_management/presentation/start/register_page.dart';
import 'package:task_management/presentation/start/reminder_permission_page.dart';
import 'package:task_management/presentation/start/splash_page.dart';
import 'package:task_management/presentation/start/verify_email_page.dart';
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
import 'package:task_management/presentation/task/pages/task_detail_page.dart';
import 'package:task_management/presentation/focus/focus_page.dart';
import 'package:task_management/presentation/projects/projects_page.dart';
import 'package:task_management/presentation/workspace/collaboration_page.dart';
import 'package:task_management/presentation/planning/planning_page.dart';

/// Builds the navigation shell and task routes.
GoRouter goRouter() {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (_, __) => const GuestWelcomePage(),
      ),
      GoRoute(
        path: '/auth',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-sent',
        builder: (_, state) {
          final extra = state.extra;
          return ResetEmailSentPage(
            email: extra is String ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/verify-email',
        builder: (_, state) {
          final extra = state.extra;
          return VerifyEmailPage(
            email: extra is String ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/reminder-permission',
        builder: (_, __) => const ReminderPermissionPage(),
      ),
      GoRoute(
        path: '/language',
        builder: (_, __) => const LanguagePage(),
      ),
      GoRoute(
        path: '/account',
        builder: (_, __) => const GuestPage(),
      ),
      GoRoute(
        path: '/views',
        builder: (_, __) => const TaskViewsPage(),
      ),
      GoRoute(
        path: '/task/:taskId',
        builder: (context, state) => TaskDetailPage(
          taskId: state.pathParameters['taskId']!,
        ),
      ),
      GoRoute(
        path: '/focus',
        builder: (_, __) => const FocusPage(),
      ),
      GoRoute(
        path: '/projects',
        builder: (_, __) => const ProjectsPage(),
      ),
      GoRoute(
        path: '/workspace',
        builder: (_, __) => const CollaborationPage(),
      ),
      GoRoute(
        path: '/planning',
        builder: (_, __) => const PlanningPage(),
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
