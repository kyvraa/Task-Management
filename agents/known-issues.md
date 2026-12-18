# Known issues and follow-up candidates

These items were confirmed by the TASK-002 source audit on 2026-12-13. They
are refactor candidates, not approved product changes. Resolve or rule out each
one with the corresponding slice in `agents/refactor-plan.md`.

## Project identity and assets

- TASK-020 moved the Flutter package to the repository root, renamed it to `task_management` and consolidated the setup documentation.
- TASK-021 sets the display name to `Task Management` and the Android, iOS, macOS and Linux identifier to `com.kyvraa.taskmanagement`.
- The missing asset declaration is resolved by TASK-003: the unused
  `lib/assets/image/` entry was removed after confirming no code references.
  `lib/assets/icons/` remains declared and `empty.png` exists. `view.dart`
  references the icon directly; a consistent asset-reference convention remains
  follow-up work in R01.
- `main.dart` imports `lib/firebase_options.dart`, but that generated file
  is absent from this checkout and is ignored by `.gitignore`. Local
  Firebase configuration must be supplied by its documented generation/setup
  process; no configuration values should be committed.

## Dependencies and architecture

- The direct dependency constraints and lockfile resolutions are recorded in
  `agents/refactor-plan.md`. They should be upgraded only after selecting a
  supported Flutter/Dart matrix and adding tests, with the FlutterFire packages
  upgraded as a compatible group.
- TASK-R03 is partially complete (TASK-004): the domain repository and get use
  case use `TaskEntities`, and data models explicitly map to/from domain values
  while owning Firestore serialization. No domain file should import `data/`.
  Mapping tests, malformed stored-value validation, and Firestore document-ID
  behavior still need verification; Flutter checks are unavailable on this VM.
- Firestore mapping assumes specific dynamic field types, and the repository's
  stream `try/catch`, `handleError`, and timeout do not define reliable async
  error semantics. Offline persistence, pending-write visibility, ordering,
  retry, and conflict behavior are not documented.
- `injectionInit` has no asynchronous registration work, uses the global `ls`
  service locator name, and provides no test reset/override seam. App startup
  initializes Firebase directly before DI, making isolated app
  tests difficult.

## Task flow and presentation

- `TaskBloc` has empty update and delete handlers. Its long-lived get stream is
  consumed with `await for`, and adding a task dispatches another get event,
  which can create duplicate subscriptions. Empty data is represented as a
  failure, and the raw stream is also subscribed to by multiple widgets.
- The three non-home routes are placeholder `test1page`, `test2page`, and
  `test3page` screens. The shell's `BottomNavigationBar` does not wire its
  selected index or `goBranch` callback, and `Endpoint.addTask` has no route.
- The add form has an undisposed text controller, an empty time display, weak
  date/time validation feedback, and partial reset behavior. Card dismissal and
  completion behavior are not implemented. Theme values and inline styles are
  inconsistent.
- TASK-009: remote messaging bootstrap and sensitive logging removed. Reminders are explicitly unavailable behind a service contract; platform implementation and task integration remain deferred. See .

## Tests, cleanup, and verification limits

- `test/widget_test.dart` is the generated counter test and does not
  exercise this app. There are no audited unit, repository, BLoC, routing, or
  meaningful widget tests.
- `observer.dart`, the BLoC, widgets, and notifications contain TODOs and
  unconditional debug prints. Production names include misspellings and
  placeholder symbols; unused route/style helpers and empty lifecycle methods
  need confirmation before removal.
- Flutter SDK is unavailable on this VM. No Flutter dependency resolution,
  analyzer, test, run, or build result is available from this audit.

TASK-005 / R07 (2026-12-14): CRUD handlers implemented; guarded emit.forEach
owns the repository listener and cancels on close. Writes no longer dispatch
get events. Compatibility streams derive from BLoC states, avoiding extra
repository listeners. Empty lists succeed. Earlier evidence is historical.
Concurrent write ordering, UI state retention and lifecycle tests remain
follow-up work. Flutter SDK validation unavailable.

TASK-006 / R10 (2026-12-14): Partially complete. Template test replaced with 15 cases in three files covering entities, fake-repository use cases, model mapping and CRUD BLoC states, empty snapshots, errors, recovery and cancellation. Existing flutter_test only; no Firebase initialization. Flutter SDK unavailable: analysis and tests unverified. Document snapshots, repository contracts, DI, widgets, navigation, integration and CI coverage remain open. Earlier template-test evidence is historical.

TASK-007 / R08 (2026-12-14): Partially complete. Task page and BLoC now live under presentation/task; imports updated. Analytics, calendar and profile pages have feature names and explicit unavailable messages; existing URLs remain. Shell selected index and goBranch are wired. MyApp owns and disposes one router per app state. Removed unused add-task endpoint; modal creation remains. Home composition and compatibility streams remain unchanged. Route/widget tests, Flutter analysis and platform navigation/state-restoration checks remain pending (SDK unavailable).

TASK-026 Batch 2 (2026-12-16): `TaskEntities`, `TaskModels`, `TaskModelsData` and `TaskData` keep their Freezed sources, but the new `TaskMetadata` field was added to the generated `.freezed.dart`/`.g.dart` files by hand because no Dart/Flutter SDK is installed here. Regenerate with `dart run build_runner build --delete-conflicting-outputs` before release and re-run analysis/tests. The new views page, route, checklist controls and status menu have no widget or device coverage; all Flutter checks remain unverified.

TASK-027 Batch 3 (2026-12-16): recurrence timing/end/count, occurrence identity, skip, series edit scopes, reminder sources/snooze/timezone/quiet hours/daily summary, Focus View and revision conflicts were added in domain, data and presentation. `TaskMetadata` gained hand-written fields, so `build_runner` regeneration is still required before release. No Flutter analysis, test, Firestore transaction or notification-delivery check ran on this VM. Conflict detection depends on the client-supplied revision being current; board moves intentionally remain merge-style. Reminder preferences are device-local and not synchronized across devices.

TASK-028 Batch 4 (2026-12-16): personal projects, saved templates and recorded-completion analytics were added. Projects and templates reuse the productivity journal as `personalProject`/`personalTemplate` entries with the identity as the document ID, so the repositories override `save` for stable upserts. The new DI registrations in `lib/injection.config.dart` were written by hand because `build_runner` cannot run on this VM; regenerate before release. The projects/templates page and updated analytics UI have no widget, device, Firestore or analytics-chart coverage, and Flutter analysis/tests remain unverified.


TASK-029 Batch 5 (2026-12-16): workspace roles, scoped revocable invites, one main assignee plus watchers, member handover, private project link/access separation, access-bound comments/attachments/mentions and append-only history were added. Collaboration records are workspace-only; personal/guest spaces receive an empty snapshot. `lib/injection.config.dart` was edited by hand and requires `build_runner` regeneration. Task assignment fields are additive `TaskMetadata` JSON, so the existing hand-written metadata codecs remain compatible. Firestore rules were expanded for roles, collaboration and private projects but were not tested in an emulator; Flutter analysis, tests, dependency resolution and device UI remain unverified on this VM.

TASK-030 Batch 6 (2026-12-16): workspace milestones, task dependencies with advisory impact warnings, workload view and aggregate team reports were added. Milestones reuse the workspace collaboration collection under the new `milestone` type, while milestone assignment and prerequisites are additive `TaskMetadata` fields (`milestoneId`/`dependsOnTaskIds`). `lib/injection.config.dart` was edited by hand and requires `build_runner` regeneration. Firestore rules were expanded for milestone access but were not tested in an emulator; Flutter analysis, tests, dependency resolution and device UI remain unverified on this VM.

Dayline redesign Flow 1 (2026-12-18): central Dayline tokens, Space Grotesk typography, theme, and reusable components now live under `lib/common/`. Space Grotesk TTF files and `OFL.txt` were downloaded into `assets/fonts/` and registered in `pubspec.yaml`; Lexend usage and its font asset were removed. `AddButton` and `BottomNav` were restyled with the shared components while preserving routing, task creation logic, and legacy tool branches. Component tests were added under `test/common/`, but Flutter analysis, dependency resolution, widget tests, and device rendering remain unverified here because the Flutter SDK is unavailable.

Dayline redesign Flow 2 (2026-12-18): start and account presentation lives under `lib/presentation/start/` with `/splash`, `/onboarding`, `/welcome`, `/auth`, `/login`, `/register`, `/forgot-password`, `/reset-sent`, `/verify-email`, `/reminder-permission`, `/language`, and `/account` routes. `GuestPage` now hosts signed-in account and space controls at `/account`; login, registration, password reset, and email verification reuse the existing Firebase Auth session contract with additive session methods in `lib/domain/account_session.dart` and `lib/data/session.dart`. `flutter_svg` and the exported brand, illustration, and flag asset directories were registered in `pubspec.yaml`, but dependency resolution and the new screens remain unverified here because the Flutter SDK is unavailable. The Google button is drawn in code and currently reports that Google sign-in is unavailable in this build; onboarding entry from splash and language-picker entry remain open product decisions.

Dayline redesign Flow 4 (2026-12-18): sheets, dialogs, overlays and the account popper live under `lib/presentation/sheets/` and are wired from quick add/edit, search filters and saved filters, task detail actions, Today review, calendar sources, projects, workspace collaboration, guest import/account actions and profile settings. Quick Add now supports planned/deadline date-only or timed values, project choice, Tanpa tanggal/Inbox and undoable completion; task detail exposes action menu, reminder/repeat picker, assignee picker, follow-up, schedule-impact review and trash confirmation. Flutter SDK is unavailable on this VM, so analysis, tests and rendering are unverified. Backend gaps kept as UI state/callbacks: theme selection and dark theme application, data export file, share-intent target URL persistence, follow-up contact persistence, device calendar source reading, weekly weekday selection persistence, and project-template milestone generation. Flutter analysis and widget/device checks remain required on a machine with the SDK.

Dayline redesign Flow 5 (2026-12-18): workspace collaboration, workspace project detail, planning tabs, profile/settings detail screens, shimmer skeletons and productivity extras now use Dayline tokens, grouped cards, member rows and shared states. New presentation routes are `/workspace/project/:projectId`, `/settings/profile`, `/settings/notifications`, `/settings/appearance`, `/settings/sync`, `/settings/privacy` and `/settings/help`; existing `/language` and `/trash` remain in place. `DaylineShimmerScreen` provides the 16 loading layouts recorded on the Shimmer page and is wired into the existing task, calendar, projects, search, detail, activity, profile, workspace and board loading states; offline banners use `assets/illustrations/offline-cloud.svg`. Settings appearance/sync/density/reminder toggles that have no domain persistence yet are held in an in-memory presentation store, and theme/dark-mode application, local-data deletion, support submission and profile editing remain UI callbacks. Flutter SDK is unavailable on this VM, so analysis, dependency resolution, widget/device tests and Firestore behavior remain unverified.
