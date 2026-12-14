# Known issues and follow-up candidates

These items were confirmed by the TASK-002 source audit on 2026-12-13. They
are refactor candidates, not approved product changes. Resolve or rule out each
one with the corresponding slice in `agents/refactor-plan.md`.

## Project identity and assets

- The Flutter package is nested under `remake/`, while the root README and
  `remake/README.md` describe different levels of the project. The package
  README is still generated starter content and the root README setup is
  incomplete.
- `remake/pubspec.yaml` still declares package name `remake` and description
  `A new Flutter project.`. Confirm the intended product/package identity
  before changing it because imports and host/generated configuration may be
  affected.
- `remake/pubspec.yaml` declares both `lib/assets/icons/` and
  `lib/assets/image/`. `lib/assets/icons/empty.png` exists, but the image
  directory does not. `view.dart` references the icon using a package asset
  path; asset declarations and references need one verified convention.
- `main.dart` imports `remake/firebase_options.dart`, but that generated file
  is absent from this checkout and is ignored by `remake/.gitignore`. Local
  Firebase configuration must be supplied by its documented generation/setup
  process; no configuration values should be committed.

## Dependencies and architecture

- The direct dependency constraints and lockfile resolutions are recorded in
  `agents/refactor-plan.md`. They should be upgraded only after selecting a
  supported Flutter/Dart matrix and adding tests, with the FlutterFire packages
  upgraded as a compatible group.
- `domain/repository/tasks_repository.dart` imports and returns
  `data/models/task_models.dart`; `domain/usecase/get_usecase.dart` does the
  same. The domain entity also owns Firestore-style `toMap` serialization and
  imports Flutter material. This is a verified layer-boundary violation.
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
