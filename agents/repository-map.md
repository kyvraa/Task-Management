# Repository map

| Path | Role |
|---|---|
| `README.md` | Repository-level project entry documentation |
| the repository root | Flutter package root (`name: task_management`) |
| `pubspec.yaml` | SDK range, dependencies, assets, and font declaration |
| `lib/main.dart` | App entry point |
| `lib/injection.dart` | Injectable entry point for generated GetIt registrations |
| `lib/observer.dart` | BLoC observer integration |
| `lib/data/` | Data sources, models, and repository implementation |
| `lib/domain/` | Task entity, repository contract, and use cases |
| `lib/presentation/` | BLoC, routes, pages, views, and presentation config |
| `lib/core/` | Shared data-state and use-case abstractions |
| `lib/common/` | Components, extensions, and styles |
| `lib/constant/` | Constants |
| `test/` | Flutter tests; quick check found `widget_test.dart` |
| `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/` | Platform host projects |

This map is intentionally concise. Check the live tree before relying on files beyond the listed entry points.

Task presentation resides in lib/presentation/task/ (pages and bloc). Analytics, calendar and profile each own a named page folder; centralized routes remain in presentation/config/route.dart. Dayline start/auth/account presentation lives in `lib/presentation/start/` and `lib/presentation/guest.dart`; routes cover splash, onboarding, guest welcome, login/register, password reset, email verification, reminder permission, language, and account screens. TASK-026 Batch 2 adds `lib/presentation/task/pages/task_views_page.dart` for Inbox/Today/Upcoming/Calendar/Projects/Activity and domain helpers under `lib/domain/task/` (lifecycle, metadata, schedule, actions, organization, templates, views) plus `lib/domain/analytics/task_progress.dart`.

TASK-027 adds `lib/presentation/focus/focus_page.dart` at `/focus`, `lib/presentation/task/pages/task_detail_page.dart`, reminder settings on the profile page, `lib/presentation/reminders/reminder_preferences_scope.dart`, and domain engines in `lib/domain/task/{task_recurrence,focus,task_sync,reminder_types}.dart` plus `lib/domain/services/reminder_preferences.dart`. A device-local `lib/data/reminder_preferences_store.dart` implements the preferences contract.

The bottom bar and My tasks menu open /tools/{focus,habits,matrix,kanban,goals,notes}. Each feature (pomodoro, habits, eisenhower, kanban, goals, notes) has lib/presentation/<feature>/{page,controller}.dart, lib/domain/<feature>.dart and lib/data/<feature>_repository.dart. Shared activity storage uses lib/data/journal.dart. Boards consume TaskBloc snapshots and use DataServices.transformTask for transactional moves. Shared analytics, board lanes and stream handling remain in lib/presentation/productivity/.

TASK-028 adds `lib/presentation/projects/projects_page.dart` at `/projects` (linked from Home), `lib/presentation/projects/controller.dart`, `lib/domain/task/personal_projects.dart`, `lib/data/personal_projects_repository.dart` and `lib/data/task_templates_repository.dart`. The analytics page now consumes `calculateTaskAnalyticsReport` from `lib/domain/analytics/task_analytics.dart`.


TASK-029 adds `lib/domain/workspace/collaboration.dart`, `lib/data/collaboration_repository.dart`, `lib/presentation/workspace/{controller,collaboration_page}.dart` at `/workspace`, and `test/domain/task_batch5_test.dart`. Task metadata assignment fields live in `lib/domain/task/task_metadata.dart`; DI, routes, task-page and profile navigation include collaboration.

TASK-030 adds `lib/domain/workspace/planning.dart`, `lib/data/planning_repository.dart`, `lib/presentation/planning/{controller,planning_page}.dart` at `/planning`, and `test/domain/task_batch6_test.dart`. Task metadata adds optional `milestoneId` and `dependsOnTaskIds`; DI, routes, Home/Profile navigation, the task detail impact warning and Firestore rules include planning records.

Dayline Flow 4 adds `lib/presentation/sheets/` with reusable sheet/dialog frames, date/clock pickers, task action sheets, filter/saved-filter sheets, workspace sheets and account/settings overlays. These are wired into the core pages, task detail, search, calendar, projects, collaboration, account/profile and quick add while reusing existing TaskBloc and account/collaboration callbacks.

Dayline Flow 5 adds `lib/common/components/member_row/` and `lib/common/components/shimmer/shimmer_screens.dart`, `lib/presentation/workspace/workspace_project_page.dart` at `/workspace/project/:projectId`, and `lib/presentation/profile/` settings pages (`settings_scaffold.dart`, `settings_preferences.dart`, `settings_profile_page.dart`, `settings_notifications_page.dart`, `settings_appearance_page.dart`, `settings_sync_page.dart`, `settings_privacy_page.dart`, `settings_help_page.dart`) at `/settings/*` while `/profile` remains the settings root. The collaboration and planning pages, trash, core loading states and productivity tool pages (`pomodoro`, `habits`, `kanban`, `eisenhower`, `goals`, `notes`) were restyled with Dayline components without changing BLoC, DI, routes or storage contracts.
