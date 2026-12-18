import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:task_management/common/components/bottom/bottom.dart';
import 'package:task_management/presentation/analytics/analytics_page.dart';
import 'package:task_management/presentation/calendar/calendar_page.dart';
import 'package:task_management/presentation/eisenhower/page.dart';
import 'package:task_management/presentation/focus/focus_page.dart';
import 'package:task_management/presentation/goals/page.dart';
import 'package:task_management/presentation/guest.dart';
import 'package:task_management/presentation/habits/page.dart';
import 'package:task_management/presentation/kanban/page.dart';
import 'package:task_management/presentation/notes/page.dart';
import 'package:task_management/presentation/planning/planning_page.dart';
import 'package:task_management/presentation/pomodoro/page.dart';
import 'package:task_management/presentation/profile/profile_page.dart';
import 'package:task_management/presentation/profile/settings_appearance_page.dart';
import 'package:task_management/presentation/profile/settings_help_page.dart';
import 'package:task_management/presentation/profile/settings_notifications_page.dart';
import 'package:task_management/presentation/profile/settings_privacy_page.dart';
import 'package:task_management/presentation/profile/settings_profile_page.dart';
import 'package:task_management/presentation/profile/settings_sync_page.dart';
import 'package:task_management/presentation/projects/projects_page.dart';
import 'package:task_management/presentation/start/guest_welcome_page.dart';
import 'package:task_management/presentation/start/language_page.dart';
import 'package:task_management/presentation/start/login_page.dart';
import 'package:task_management/presentation/start/onboarding_page.dart';
import 'package:task_management/presentation/start/password_recovery_page.dart';
import 'package:task_management/presentation/start/register_page.dart';
import 'package:task_management/presentation/start/reminder_permission_page.dart';
import 'package:task_management/presentation/start/splash_page.dart';
import 'package:task_management/presentation/start/verify_email_page.dart';
import 'package:task_management/presentation/task/bloc/export.dart';
import 'package:task_management/presentation/task/pages/search_page.dart';
import 'package:task_management/presentation/task/pages/task_detail_page.dart';
import 'package:task_management/presentation/task/pages/task_page.dart';
import 'package:task_management/presentation/task/pages/task_views_page.dart';
import 'package:task_management/presentation/task/pages/trash_page.dart';
import 'package:task_management/presentation/workspace/collaboration_page.dart';
import 'package:task_management/presentation/workspace/workspace_project_page.dart';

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
        path: '/search',
        builder: (_, __) => const SearchPage(),
      ),
      GoRoute(
        path: '/activity',
        builder: (_, __) => const ActivityPage(),
      ),
      GoRoute(
        path: '/trash',
        builder: (_, __) => const TrashPage(),
      ),
      GoRoute(
        path: '/task/:taskId',
        builder: (context, state) => TaskDetailPage(
          taskId: state.pathParameters['taskId']!,
        ),
      ),
      GoRoute(
        path: '/project/:projectId',
        builder: (context, state) => ProjectDetailPage(
          projectId: state.pathParameters['projectId']!,
        ),
      ),
      GoRoute(
        path: '/analytics',
        builder: (_, __) => const AnalyticsPage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, __) => const ProfilePage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, __) => const ProfilePage(),
      ),
      GoRoute(
        path: '/settings/profile',
        builder: (_, __) => const SettingsProfilePage(),
      ),
      GoRoute(
        path: '/settings/notifications',
        builder: (_, __) => const SettingsNotificationsPage(),
      ),
      GoRoute(
        path: '/settings/appearance',
        builder: (_, __) => const SettingsAppearancePage(),
      ),
      GoRoute(
        path: '/settings/sync',
        builder: (_, __) => const SettingsSyncPage(),
      ),
      GoRoute(
        path: '/settings/privacy',
        builder: (_, __) => const SettingsPrivacyPage(),
      ),
      GoRoute(
        path: '/settings/help',
        builder: (_, __) => const SettingsHelpPage(),
      ),
      GoRoute(
        path: '/focus',
        builder: (_, __) => const FocusPage(),
      ),
      GoRoute(
        path: '/workspace',
        builder: (_, __) => const CollaborationPage(),
      ),
      GoRoute(
        path: '/workspace/project/:projectId',
        builder: (context, state) => WorkspaceProjectPage(
          projectId: state.pathParameters['projectId']!,
        ),
      ),
      GoRoute(
        path: '/planning',
        builder: (_, __) => const PlanningPage(),
      ),
      GoRoute(
        path: '/tools/focus',
        builder: (_, __) => const PomodoroPage(),
      ),
      GoRoute(
        path: '/tools/habits',
        builder: (_, __) => const HabitsPage(),
      ),
      GoRoute(
        path: '/tools/matrix',
        builder: (_, __) => const EisenhowerPage(),
      ),
      GoRoute(
        path: '/tools/kanban',
        builder: (_, __) => const KanbanPage(),
      ),
      GoRoute(
        path: '/tools/goals',
        builder: (_, __) => const GoalsPage(),
      ),
      GoRoute(
        path: '/tools/notes',
        builder: (_, __) => const NotesPage(),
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
                path: '/homepage',
                builder: (_, __) => const TaskPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/inbox',
                builder: (_, __) => const InboxPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/calendar',
                builder: (_, __) => const CalendarPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/projects',
                builder: (_, __) => const ProjectsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/upcoming',
                builder: (_, __) => const UpcomingPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
