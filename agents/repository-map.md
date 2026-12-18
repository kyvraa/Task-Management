# Repository map

> Superseded 2026-12-18: Kanban, Pomodoro, Habits, Eisenhower, Goals and Notes were removed because they have no Figma screens (see `docs/figma-match-audit.md`). Mentions of those tools below are historical. Focus View remains.

| Path | Role |
|---|---|
| `README.md` | Repository-level project entry documentation |
| the repository root | Flutter package root (`name: task_management`) |
| `pubspec.yaml` | SDK range, dependencies, assets, and font declaration |
| `lib/main.dart` | App entry point |
| `lib/core/di/injection.dart` | Injectable entry point for generated GetIt registrations |
| `lib/core/utils/observer.dart` | BLoC observer integration |
| `lib/data/` | Data sources, models, and repository implementation |
| `lib/domain/` | Task entity, repository contract, and use cases |
| `lib/presentation/` | `views/<feature>/` screens, `viewmodel/<feature>/` BLoC/Cubit, `components/`, `routes/`, `themes/` (thesis-mobile layout) |
| `lib/core/` | Shared data-state and use-case abstractions |
| `test/` | Flutter tests; quick check found `widget_test.dart` |
| `android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/` | Platform host projects |

This map is intentionally concise. Check the live tree before relying on files beyond the listed entry points.

Screens live in `lib/presentation/views/<feature>/`, BLoC/Cubit in `lib/presentation/viewmodel/<feature>/`, shared UI in `lib/presentation/components/`, tokens/theme in `lib/presentation/themes/`, centralized routes in `lib/presentation/routes/route.dart`. Dayline start/auth/account screens live in `lib/presentation/views/start/` and `lib/presentation/views/account/guest.dart`; routes cover splash, onboarding, guest welcome, login/register, password reset, email verification, reminder permission, language, and account screens. TASK-026 Batch 2 adds `lib/presentation/views/task/task_views_page.dart` for Inbox/Today/Upcoming/Calendar/Projects/Activity and domain helpers under `lib/domain/entities/task/` (lifecycle, metadata, schedule, actions, organization, templates, views) plus `lib/domain/entities/analytics/task_progress.dart`.

TASK-027 adds `lib/presentation/views/focus/focus_page.dart` at `/focus`, `lib/presentation/views/task/task_detail_page.dart`, reminder settings on the profile page, `lib/presentation/core/reminder_preferences_scope.dart`, and domain engines in `lib/domain/entities/task/{task_recurrence,focus,task_sync,reminder_types}.dart` plus `lib/domain/services/reminder_preferences.dart`. A device-local `lib/data/repositories/reminders/reminder_preferences_store.dart` implements the preferences contract.

The bottom bar and My tasks menu open /tools/{focus,habits,matrix,kanban,goals,notes}. Each feature (pomodoro, habits, eisenhower, kanban, goals, notes) has lib/presentation/views/<feature>/page.dart, lib/presentation/viewmodel/<feature>/controller.dart, lib/domain/entities/<feature>/<feature>.dart and lib/data/repositories/<feature>/<feature>_repository.dart. Shared activity storage uses lib/data/repositories/journal/journal.dart. Boards consume TaskBloc snapshots and use DataServices.transformTask for transactional moves. Shared analytics, board lanes and stream handling remain in lib/presentation/views/productivity/ + viewmodel/productivity/.

TASK-028 adds `lib/presentation/views/projects/projects_page.dart` at `/projects` (linked from Home), `lib/presentation/viewmodel/projects/controller.dart`, `lib/domain/entities/task/personal_projects.dart`, `lib/data/repositories/projects/personal_projects_repository.dart` and `lib/data/repositories/templates/task_templates_repository.dart`. The analytics page now consumes `calculateTaskAnalyticsReport` from `lib/domain/entities/analytics/task_analytics.dart`.


TASK-029 adds `lib/domain/entities/workspace/collaboration.dart`, `lib/data/repositories/collaboration/collaboration_repository.dart`, `lib/presentation/views/workspace/collaboration_page.dart` + `lib/presentation/viewmodel/workspace/controller.dart` at `/workspace`, and `test/domain/task_batch5_test.dart`. Task metadata assignment fields live in `lib/domain/entities/task/task_metadata.dart`; DI, routes, task-page and profile navigation include collaboration.

TASK-030 adds `lib/domain/entities/workspace/planning.dart`, `lib/data/repositories/planning/planning_repository.dart`, `lib/presentation/views/planning/planning_page.dart` + `lib/presentation/viewmodel/planning/controller.dart` at `/planning`, and `test/domain/task_batch6_test.dart`. Task metadata adds optional `milestoneId` and `dependsOnTaskIds`; DI, routes, Home/Profile navigation, the task detail impact warning and Firestore rules include planning records.

Dayline Flow 4 adds `lib/presentation/components/sheets/` with reusable sheet/dialog frames, date/clock pickers, task action sheets, filter/saved-filter sheets, workspace sheets and account/settings overlays. These are wired into the core pages, task detail, search, calendar, projects, collaboration, account/profile and quick add while reusing existing TaskBloc and account/collaboration callbacks.

Dayline Flow 5 adds `lib/presentation/components/member_row/` and `lib/presentation/components/shimmer/shimmer_screens.dart`, `lib/presentation/views/workspace/workspace_project_page.dart` at `/workspace/project/:projectId`, and `lib/presentation/views/profile/` settings pages (`settings_scaffold.dart`, `settings_preferences.dart`, `settings_profile_page.dart`, `settings_notifications_page.dart`, `settings_appearance_page.dart`, `settings_sync_page.dart`, `settings_privacy_page.dart`, `settings_help_page.dart`) at `/settings/*` while `/profile` remains the settings root. The collaboration and planning pages, trash, core loading states and productivity tool pages (`pomodoro`, `habits`, `kanban`, `eisenhower`, `goals`, `notes`) were restyled with Dayline components without changing BLoC, DI, routes or storage contracts.

2026-12-18: Repository contracts live per feature under `lib/domain/repositories/` (task, workspace, planning, projects, templates, activity, reminders, account session service); data implementations and BLoC/use cases depend on those domain contracts. Manual Dart files are kept at or below 1000 lines: collaboration/planning pages, task sheet actions and core widgets are split into `part` files by responsibility.
