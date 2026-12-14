# Known issues and follow-up candidates

These items were confirmed by the TASK-002 source audit on 2026-12-13. They
are refactor candidates, not approved product changes. Resolve or rule out each
one with the corresponding slice in `agents/refactor-plan.md`.

## Project identity and assets

- The Flutter package is nested under `remake/`, while the root README and
  `remake/README.md` describe different levels of the project. The package
  README is still generated starter content and the root README setup is
  incomplete.
- Package metadata is partially resolved by TASK-003: `remake/pubspec.yaml`
  now describes the task app and real-time Firebase Firestore synchronization.
  The package name remains `remake`; confirm the intended product/package
  identity in a separate slice because imports and host/generated configuration
  may be affected.
- The missing asset declaration is resolved by TASK-003: the unused
  `lib/assets/image/` entry was removed after confirming no code references.
  `lib/assets/icons/` remains declared and `empty.png` exists. `view.dart`
  references the icon directly; a consistent asset-reference convention remains
  follow-up work in R01.
- `main.dart` imports `remake/firebase_options.dart`, but that generated file
  is absent from this checkout and is ignored by `remake/.gitignore`. Local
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
  initializes Firebase and messaging directly before DI, making isolated app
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
- Messaging initializes permission/token/background handling but prints token
  and message data, force-unwraps a nullable notification, and leaves
  `taskReminder` as a no-op. Product scope and platform behavior are undefined.

## Tests, cleanup, and verification limits

- `remake/test/widget_test.dart` is the generated counter test and does not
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
