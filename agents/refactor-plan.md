# Comprehensive refactor plan

**Task:** TASK-002  
**Audit date:** 2026-12-13  
**Scope:** `remake/` Flutter package and repository-level documentation  
**Deliverable status:** Plan only; no application code is changed by this task.

## How to use this plan

This plan is based on a source audit of the 36 tracked Dart files under
`remake/lib/`, the package manifests and lockfile, both README files, the
existing test, and the current repository guidance. Evidence below describes
current code, while target patterns are proposed work. Slices are ordered and
should be delivered as reviewable changes rather than as one large rewrite.

The Flutter SDK is unavailable in this environment. Every verification command
below is therefore a command for the next environment with Flutter installed;
this audit did not run `flutter pub get`, `flutter analyze`, `flutter test`, or a
build.

## Current strengths assessed as already usable

These areas do not need wholesale replacement, but they should be preserved or
tightened during the slices below:

- `remake/` is a recognizable Flutter package with platform hosts for Android,
  iOS, Linux, macOS, web, and Windows, and a committed `pubspec.lock`.
- The code already has separate `data/`, `domain/`, `presentation/`, and
  `core/` directories, plus a single composition point in `injection.dart`.
- `TaskEntities` and `TaskData` are immutable-looking value objects with
  `Equatable` support and null-safe fields.
- Firestore access is located under `data/datasource/`, rather than directly in
  widgets, and a repository implementation exists between it and the BLoC.
- Routing is centralized in `presentation/config/route.dart`, and the router
  uses `StatefulShellRoute` as a reasonable basis for persistent tab state.
- The declared Lexend font file and `lib/assets/icons/empty.png` are present in
  the checkout. TASK-003 removed the unused missing asset directory declaration.
- The package uses `const` constructors in several entities and widgets and
  already has a small shared component and styling vocabulary.

## Recommended architectural direction

Keep BLoC as the presentation state mechanism for this refactor. It is already
the package's active state-management convention, is directly supported by the
existing dependency set, and can provide testable event/state contracts. Align
it with clean architecture by moving feature-specific orchestration into a
`task` feature, making the domain contracts model-only, and keeping Firebase
behind data interfaces.

An MVVM migration is a viable later option if the product needs view models
shared by non-Flutter surfaces or a team standard requires it. It would make
screen state read naturally as observable view-model properties, but a
simultaneous BLoC-to-MVVM conversion would combine a state-management change
with a data-boundary change and substantially increase regression risk. If MVVM
is selected later, migrate one feature at a time behind the same use-case and
repository interfaces; do not introduce BLoC and view models for the same
screen without an explicit ownership rule.

## Dependency and SDK baseline (audit record)

Versions below are the declared constraints and lockfile resolutions observed
on the audit date. They are not a claim about the current latest versions on
pub.dev.

| Package | Declared constraint | Locked version | Planned action |
|---|---:|---:|---|
| `cloud_firestore` | `^4.14.0` | `4.14.0` | Upgrade with the FlutterFire group after establishing the supported Flutter/Dart matrix. |
| `firebase_core` | `^2.24.2` | `2.24.2` | Upgrade with the FlutterFire group; verify initialization on every supported host. |
| `firebase_messaging` | `^14.7.10` | `14.7.10` | Upgrade with the FlutterFire group; verify permissions, background delivery, and platform setup. |
| `flutter_bloc` | `^8.1.5` | `8.1.5` | Upgrade after BLoC tests exist; review event handler and observer API changes. |
| `get_it` | `^7.6.7` | `7.6.7` | Upgrade after DI tests exist; preserve override/reset support for tests. |
| `go_router` | `^13.2.0` | `13.2.0` | Upgrade after route tests exist; specifically review `StatefulShellRoute` behavior. |
| `table_calendar` | `^3.1.1` | `3.1.1` | Upgrade after the add-task form has widget coverage. |
| `lucide_icons` | `^0.257.0` | `0.257.0` | Upgrade last among UI packages, or replace only after an icon inventory. |

The package constraint is `sdk: ">=3.1.0 <4.0.0"`. The upgrade sequence should
be: select and document a supported Flutter/Dart toolchain; run dependency
outdating and resolve the FlutterFire family together; upgrade state/DI/routing
packages; upgrade calendar/icon/UI packages; then refresh the lockfile and run
the complete verification matrix. Major-version risks include plugin platform
requirements, generated Firebase setup, Firestore API changes, router shell API
changes, and null-safety/analyzer changes. Do not perform a broad major upgrade
until the tests in TASK-R10 exist.

## Ordered refactor slices

### TASK-R01 — Establish package identity, root structure, and assets

- **Status (TASK-003, 2026-12-13):** Partially complete. Removed the unused
  missing image asset declaration, replaced the template package description
  with the task app's Firebase Firestore sync description, and corrected the
  root README clone URL capitalization. The package remains under `remake/`
  with name `remake`; package identity, broader README/setup documentation, and
  asset-reference conventions remain for later slices. Flutter verification is
  pending because the SDK is unavailable.
- **Paths:** `README.md`, `remake/README.md`, `remake/pubspec.yaml`,
  `remake/lib/assets/`, repository root layout.
- **Evidence (TASK-002 audit, before TASK-003):** The Flutter package is nested
  in `remake/`; its manifest said `name: remake` and
  `description: A new Flutter project.`; the root README described a task app
  but ended after a clone command; the package README was generated starter
  text. `pubspec.yaml` declared
  `lib/assets/icons/` and `lib/assets/image/`; the icons directory and
  `empty.png` exist, but `lib/assets/image/` does not. The app currently refers
  to `lib/assets/icons/empty.png` directly from a widget.
- **Target pattern:** Make `remake/` the explicit package/application root in
  contributor documentation. Confirm the intended public product/package name
  and description before changing manifest identity. Either create and use a
  real image asset directory or remove the unused declaration. Use a stable
  asset namespace and reference declared asset paths consistently.
- **Risk:** Medium. Renaming the package affects imports, generated host files,
  Firebase configuration names, and any external automation. Asset path changes
  can fail only at runtime or build time.
- **Complexity:** S (documentation/configuration) if identity is confirmed; M
  if host and generated configuration must be regenerated.
- **Order/dependencies:** First. Identity and asset decisions are prerequisites
  for later route, test, and release work; do not rename by assumption.
- **Acceptance criteria:** Root and package READMEs identify the same app,
  package root, setup prerequisites, supported platforms, Firebase configuration
  location/name, and verification commands. `pubspec.yaml` declares only
  existing asset directories or includes the intended directory. Product name
  and package description are approved and consistent with host metadata.
- **Verification:** From `remake/`, run `flutter pub get`, `flutter analyze`,
  and a debug build or `flutter test` asset-loading coverage. Inspect the built
  asset manifest. Flutter SDK unavailable here; none of these commands were
  run.

### TASK-R02 — Baseline and upgrade dependencies safely

- **Status (TASK-011, 2026-12-14):** Partially complete. See
  [dependency-baseline.md](dependency-baseline.md) for direct versions, update
  boundaries and Firebase options status. Registry outdating, toolchain selection
  and SDK/platform validation remain open. No dependency changes.

- **Paths:** `remake/pubspec.yaml`, `remake/pubspec.lock`,
  `remake/analysis_options.yaml`, platform plugin configuration.
- **Evidence:** The direct versions and SDK constraint are recorded above and
  the lockfile resolves the same direct versions. The package uses Firebase
  Core/Firestore/Messaging, BLoC, GetIt, GoRouter, Table Calendar, Lucide
  Icons, Equatable, and Flutter Lints. The repository has no verified SDK run
  on this VM.
- **Target pattern:** Maintain a supported Flutter/Dart/package compatibility
  matrix and update one dependency family at a time. Keep direct dependencies
  minimal, commit the intentional lockfile update, and document any required
  platform migration. Preserve the current SDK constraint until the code and
  host projects are validated against a newer baseline.
- **Risk:** High for FlutterFire and GoRouter major upgrades; medium for BLoC,
  GetIt, Table Calendar, and icons. A dependency change can expose existing
  analyzer errors rather than cause them.
- **Complexity:** M.
- **Order/dependencies:** After R01; before or alongside implementation only
  when a package blocks a planned change. R10 test coverage is a gate for major
  upgrades. Upgrade FlutterFire first as a group, then state/DI/router, then UI
  packages.
- **Acceptance criteria:** The supported Flutter and Dart versions are written
  down; `pubspec.yaml` constraints are intentional; `pubspec.lock` changes are
  reviewed; no package is upgraded solely because a newer version exists; all
  supported platform plugin requirements are checked; analyzer and tests pass
  on the selected toolchain.
- **Verification:** Run `flutter pub outdated`, `flutter pub get`,
  `flutter analyze`, `flutter test`, and representative Android/iOS/web builds
  after each dependency group. Flutter SDK unavailable here; not run.

### TASK-R03 — Restore domain/data boundaries and mapping direction

- **Status (TASK-004, 2026-12-13):** Partially complete. The task repository
  contract and get use case now return `TaskEntities`; Firestore DTOs compose
  domain values and map explicitly to/from them in the data layer. Removed
  persistence serialization and the Flutter material import from the domain
  entity. The Firestore field layout is preserved. Mapping tests and validation
  of malformed stored values and ID behavior remain open; Flutter verification
  is pending because the SDK is unavailable.
- **Paths:** `remake/lib/domain/entities/task_entities.dart`,
  `remake/lib/domain/repository/tasks_repository.dart`,
  `remake/lib/domain/usecase/get_usecase.dart`,
  `remake/lib/data/models/task_models.dart`,
  `remake/lib/data/repository/tasks_repo_impl.dart`,
  `remake/lib/core/`.
- **Evidence (TASK-002 audit, before TASK-004):** The domain repository
  imported `data/models/task_models.dart` and returned `Stream<List<TaskModels>>`;
  the get use case also returned `TaskModels`. `TaskModels` subclassed the
  domain entity. `TaskEntities.toMap` contained persistence serialization and
  the entity imported `flutter/material.dart` although it only needed
  domain/value semantics. TASK-004 removed these boundary violations and
  retained the existing Firestore field layout through data-model mapping.
- **Target pattern:** Domain owns `Task`, `TaskDetails`, `Priority`, and
  repository contracts expressed only in domain types. Data owns Firestore DTOs
  and explicit `toDomain`/`fromDocument` mapping. Prefer composition over a
  data model subclassing a domain entity. Keep Firestore field names, document
  IDs, timestamps, and serialization out of the domain. Decide whether IDs are
  generated by the data source or supplied by the domain, then enforce that
  decision consistently.
- **Risk:** High because mapping changes can affect existing documents and UI
  equality. Existing Firestore documents require a backward-compatible read
  migration or a documented migration.
- **Complexity:** M.
- **Order/dependencies:** After R01; foundational for R04, R05, R07, and R10.
  Complete contract changes before moving BLoC handlers.
- **Acceptance criteria:** No domain file imports Firebase, Flutter UI
  libraries, or data models. Repository interfaces accept and return domain
  values. Every Firestore document read/write has a tested mapping boundary,
  including IDs, priority, completion, and date/time values. Existing data
  remains readable or has an explicit migration. **Status:** Import/type
  boundary and mapping implementation are in place; mapping tests and
  verification of existing-data compatibility remain pending.
- **Verification:** Run domain/model unit tests, repository contract tests with
  fakes, `flutter analyze`, and a Firestore emulator or controlled integration
  test. Flutter SDK unavailable here; not run.

### TASK-R04 — Make use cases, result types, and validation explicit

- **Paths:** `remake/lib/core/usecase/usecase.dart`,
  `remake/lib/core/resource/datastate.dart`,
  `remake/lib/domain/usecase/*.dart`,
  `remake/lib/domain/entities/task_entities.dart`.
- **Evidence:** The generic use-case APIs use optional parameters and the
  delete/update use cases force unwrap `params!`; add throws a generic
  `Exception` for an empty title. `DataState` exposes nullable `value` and
  nullable string `err`, with no typed failure category. Empty task lists are
  currently represented as a task failure in the BLoC.
- **Target pattern:** Use required, typed command parameters (or dedicated
  `AddTaskParams`, `UpdateTaskParams`, and `TaskId` values), validate domain
  invariants before reaching data, and return a typed result/failure model.
  Represent loading, empty, data, and error as distinct states. Keep user-facing
  message localization/presentation concerns outside domain failures.
- **Risk:** Medium. Error text currently reaches the UI directly, so changing
  failure types requires a presentation mapping.
- **Complexity:** M.
- **Order/dependencies:** After R03; before R07 and R10. R05 should map
  infrastructure failures into the result model.
- **Acceptance criteria:** No production force unwrap is needed for use-case
  inputs; invalid commands are rejected deterministically; all four operations
  have defined success/failure behavior; empty results are not errors; failures
  retain a safe category and cause for logging without exposing raw backend
  text to users.
- **Verification:** Unit-test valid/invalid command cases and each failure
  mapping; run `flutter analyze` and `flutter test`. Flutter SDK unavailable
  here; not run.

### TASK-R05 — Isolate Firestore, mapping, error handling, and sync policy

- **Paths:** `remake/lib/data/datasource/services.dart`,
  `remake/lib/data/models/task_models.dart`,
  `remake/lib/data/repository/tasks_repo_impl.dart`, Firebase platform setup,
  `remake/lib/core/resource/`.
- **Evidence:** `DataServices` constructs a global
  `FirebaseFirestore.instance.collection('task')`, accepts domain entities,
  and catches generic exceptions. The `try/catch` around `snapshots()` cannot
  reliably catch errors emitted later by the stream. `TasksRepositoryImpl`
  adds a `handleError` side effect and a timeout whose callback returns an
  exception rather than clearly adding an error. `TaskModels.fromDoc` assumes a
  map, accesses `doc["priority"]` directly, and assumes the date is an integer
  millisecond value. No retry, connectivity, pending-write, or conflict policy
  is defined.
- **Target pattern:** Inject a Firestore client or data-source interface;
  keep collection paths and field keys in data; use typed converters and
  defensive parsing; translate `FirebaseException` codes into stable failures;
  preserve stream cancellation and error semantics; and document Firestore
  offline persistence, pending writes, ordering, retry, and last-write/conflict
  behavior. Keep repository methods thin and deterministic.
- **Risk:** High. Offline writes can appear successful locally and sync later;
  changing date representation or ordering can change user-visible task lists.
- **Complexity:** L.
- **Order/dependencies:** After R03/R04; before R07. The sync policy must be
  agreed before UI messaging and tests are finalized.
- **Acceptance criteria:** Data-source tests cover add, update, delete, initial
  snapshot, permission denied, unavailable/network failure, malformed fields,
  stream error, cancellation, and offline-to-online reconciliation. The
  repository exposes only domain values and typed failures. The documented
  policy explains local cache visibility, pending writes, ordering, retries,
  and conflicts.
- **Verification:** Run data/repository tests with fakes, Firestore emulator
  integration tests, `flutter analyze`, and device tests with network toggling.
  Flutter SDK unavailable here; not run.

### TASK-R06 — Make bootstrap, DI, and global observation testable

- **Paths:** `remake/lib/main.dart`, `remake/lib/injection.dart`,
  `remake/lib/observer.dart`, `remake/firebase_options.dart` (local/generated
  configuration), `remake/.gitignore`.
- **Evidence:** `main` initializes Firebase, initializes notifications, then
  calls `injectionInit`; `firebase_options.dart` is imported by `main.dart` but
  is absent from this checkout because it is ignored. `injectionInit` is async
  without async registration work, uses the short global name `ls`, registers
  concrete use-case implementation types, and has no reset/override path.
  `MyBlocObserver` prints every event/change/transition and contains TODOs.
- **Target pattern:** Keep a small composition root that accepts environment
  dependencies, make registration synchronous/idempotent where possible, bind
  abstractions to implementations, expose a test-only reset/override scope,
  and construct the router/BLoC graph once per app scope. Provide a startup
  failure path for initialization errors. Replace unconditional prints with a
  configurable logger and redact sensitive values.
- **Risk:** Medium to high. Initialization order and Firebase generated setup
  are platform-sensitive; changing the service locator lifecycle can affect
  every screen.
- **Complexity:** M.
- **Order/dependencies:** After R03/R05; before R07 and R10. Preserve the
  existing BLoC flow while introducing seams.
- **Acceptance criteria:** Production startup has explicit initialization
  stages and user-visible failure handling; tests can construct the app without
  live Firebase or messaging; DI resolves repository/use-case/BLoC interfaces
  predictably; observer output is disabled or level-controlled in release;
  generated Firebase configuration remains local/configured without secrets in
  source control.
- **Verification:** Run a bootstrap/DI test with fakes, `flutter analyze`,
  debug startup on each target host, and a release-mode logging check. Flutter
  SDK unavailable here; not run.

### TASK-R07 — Complete task BLoC lifecycle and feature state flow

- **Paths:** `remake/lib/presentation/bloc/task_bloc.dart`,
  `task_event.dart`, `task_state.dart`, `export.dart`, task use cases.
- **Evidence:** Add is implemented, but `_updateTask` and `_deleteTask` are
  empty. `_getTask` uses `await for` on a long-lived stream; each add dispatches
  another `GetTasksEvents`, which can create duplicate subscriptions. The BLoC
  exposes raw data streams for widgets to subscribe to independently. It does
  not emit `TaskLoading` in the shown handlers, and maps an empty list to
  `TaskFailed`. Event naming includes `UpdateTasksEvemts`. Operation feedback
  and error handling are not symmetrical across CRUD actions.
- **Target pattern:** Use one feature-scoped BLoC subscription to the repository
  stream, close/cancel it with the BLoC, and model states as a predictable
  immutable union: initial/loading, loaded (including empty), submitting,
  operation success, and failure. Implement all CRUD events and make repeated
  events idempotent or explicitly serialized. Rename events and keep event
  handlers thin by delegating validation/use-case work.
- **Risk:** High for stream lifecycle and concurrent writes; duplicate listeners
  can cause duplicated network reads and state races.
- **Complexity:** L.
- **Order/dependencies:** After R04-R06; before presentation decomposition and
  R10 BLoC/widget tests.
- **Acceptance criteria:** Add/update/delete each invoke the intended use case
  once, report loading/success/failure, and refresh through the existing stream
  rather than starting a second listener. Empty data renders an empty state.
  Closing the BLoC cancels all subscriptions. State transitions are documented
  and covered by tests.
- **Verification:** Run BLoC tests with fake use cases and controlled streams,
  inspect subscription counts, then run widget tests and `flutter analyze`.
  Flutter SDK unavailable here; not run.

### TASK-R08 — Reorganize presentation by feature and repair routing

- **Paths:** `remake/lib/presentation/view/view.dart`,
  `remake/lib/presentation/page/test1page.dart`, `test2page.dart`,
  `test3page.dart`, `remake/lib/presentation/config/route.dart`,
  `remake/lib/common/components/bottom/bottom.dart`,
  `remake/lib/constant/endpoint.dart`.
- **Evidence:** The home screen is a 326-line `view.dart` containing page
  composition, BLoC listeners, nested stream builders, layout, error UI, and
  task list behavior. The three routed pages are named `test1page` etc., show
  placeholder text, and two state classes are misnamed `_Page3State`. The
  `StatefulShellRoute` defines branches, but `BottomNavigationBar` does not
  provide a selected index or call `navigationShell.goBranch`. `Endpoint.addTask`
  is declared but has no route. `goRouter()` creates a new router on each
  `MyApp.build`.
- **Target pattern:** Organize presentation as feature folders, for example
  `presentation/task/` for page, widgets, BLoC, and routes, with `common/` only
  for genuinely reusable UI. Keep route definitions typed and centralized;
  create the router at app scope; wire shell index and tab navigation; remove
  placeholder route names when feature names are known. Keep page widgets thin
  and move reusable visual sections into views/components.
- **Risk:** Medium. Deep links, tab state, and route restoration can regress if
  the shell is rewritten without route tests.
- **Complexity:** L.
- **Order/dependencies:** After R07 for task state ownership; can begin route
  inventory after R01. Requires R10 route/widget tests before large moves.
- **Acceptance criteria:** Each visible route has a product name, a defined
  purpose, and a test; shell navigation updates the selected tab and preserves
  branch state; add-task navigation is either implemented or removed from the
  endpoint enum; one app-scoped router is used; home composition no longer owns
  raw Firestore-derived streams.
- **Verification:** Run route parsing/deep-link tests, shell navigation widget
  tests, `flutter analyze`, and Android/iOS/web smoke runs. Flutter SDK
  unavailable here; not run.

### TASK-R09 — Consolidate components, theme, accessibility, and form behavior

- **Paths:** `remake/lib/common/components/add/add.dart`, `card/card.dart`,
  `bottom/bottom.dart`, `clip/clip.dart`, `remake/lib/common/style/**`,
  `remake/lib/presentation/view/view.dart`.
- **Evidence:** UI uses repeated inline colors, dimensions, text styles, and
  transition definitions. `themeData()` leaves the font-family assignment
  commented while individual text styles use Lexend. `ColorsApp` exposes
  mutable static colors and a random-color helper with no observed use. The
  add form has a controller without `dispose`, an empty time display row,
  nullable date/time paths, weak validation feedback, and resets only some
  fields. The card does not display completion state; dismiss handling is empty.
  The home screen uses prints and a direct asset path and does not expose clear
  semantics for actions.
- **Target pattern:** Define a small immutable theme/design-token layer and use
  theme extensions or const values for colors, spacing, typography, and icon
  sizes. Split the add form into a validated form controller/view and reusable
  field widgets; dispose controllers; show selected date/time and validation
  errors; expose accessible labels and touch targets. Make task cards render
  completion and route dismiss actions through the BLoC. Prefer `const`, stable
  keys, and responsive constraints over fixed screen-height arithmetic.
- **Risk:** Medium. Visual refactoring can change layout across desktop and
  mobile; form changes can alter task creation semantics.
- **Complexity:** M.
- **Order/dependencies:** After R07; use R01 asset decisions and R08 feature
  ownership. R10 widget coverage should be added as each component moves.
- **Acceptance criteria:** No production debug prints remain in widgets; add
  form lifecycle and validation are safe; selected values are visible;
  completion/delete actions are wired; theme values are consistent; semantics
  tests cover actionable controls; the UI remains usable at supported widths.
- **Verification:** Run focused widget tests, semantics/accessibility checks,
  golden or screenshot review where appropriate, `flutter analyze`, and mobile,
  web, and desktop smoke runs. Flutter SDK unavailable here; not run.

### TASK-R10 — Replace the template test with a layered test strategy

- **Paths:** `remake/test/widget_test.dart`, new tests under
  `remake/test/domain/`, `data/`, `presentation/`, `common/`, and optional
  integration tests; `remake/lib/injection.dart` test seam.
- **Evidence:** The only test is the generated counter smoke test. It imports
  `MyApp`, expects text `0`/`1`, and taps an add icon that does not represent
  the task app. The app entry point initializes Firebase and messaging and the
  checkout lacks the ignored generated `firebase_options.dart`, so the test
  is not an appropriate isolated app test.
- **Target pattern:** Replace the counter test with a test pyramid: pure unit
  tests for entities, validation, date/priority mapping, and failure mapping;
  repository/data-source tests using fakes or a Firestore emulator; BLoC tests
  for every event and stream lifecycle; widget tests for add form, empty/loading
  /error/data states, cards, and navigation; and a small number of platform or
  emulator integration tests for Firebase and messaging configuration.
- **Risk:** Medium. Emulator tests are slower and platform notification tests
  are environment-dependent; fake tests must not accidentally validate an
  implementation detail instead of behavior.
- **Complexity:** L (initial setup), then S/M per slice.
- **Order/dependencies:** Begin scaffolding after R03/R06; complete alongside
  R04-R09. This is the verification gate for R02 upgrades and release work.
- **Acceptance criteria:** The template counter assertions are removed; tests
  cover all four task operations, malformed data, empty data, stream errors,
  validation, DI overrides, route navigation, and key user interactions. Tests
  do not require live production Firebase credentials. CI documents which
  emulator/platform checks are mandatory and which are environment-specific.
- **Verification:** With Flutter installed, run `flutter test`, targeted test
  files, and integration tests with the documented emulator configuration;
  run `flutter analyze` as a prerequisite. Flutter SDK unavailable here; no
  test result is claimed.

### TASK-R11 — Define Firebase Messaging and reminders as a real feature

- **Paths:** `remake/lib/data/datasource/notifications.dart`, bootstrap,
  platform notification configuration, task domain/data contracts if reminder
  state is persisted.
- **Evidence:** `PushNotificationsServices.initNotification` requests
  permission, obtains a token, prints it, and registers a background handler.
  The handler force-unwraps `message.notification`. `taskReminder` only checks
  whether a deadline is in the future and schedules nothing. There is no token
  ownership, foreground message handling, token refresh handling, notification
  channel/local notification implementation, or task-to-reminder integration.
- **Target pattern:** Decide whether the product needs remote push, local
  scheduled reminders, or both. Define a notification port in the application
  layer and keep Firebase Messaging plus platform details in data/infrastructure.
  Register the top-level background handler correctly, handle nullable payloads,
  permission states, token rotation, foreground behavior, and privacy/logging
  requirements. Connect reminders to a task lifecycle only after scheduling and
  cancellation semantics are defined.
- **Risk:** High across iOS/Android/web; notification behavior depends on host
  capabilities and user permission. Logging tokens is sensitive and must not
  remain in production output.
- **Complexity:** L if implemented; S if the unused feature is explicitly
  removed from bootstrap and documented as out of scope.
- **Order/dependencies:** Decide product scope after R01 and R05; implement
  after R06 and R07. Do not upgrade messaging independently of the FlutterFire
  group in R02.
- **Acceptance criteria:** The product decision is recorded; initialization
  is injectable and failure-tolerant; no token or raw message is printed in
  release; null/permission/error cases are handled; reminder creation,
  replacement, cancellation, and time-zone behavior are specified and tested
  if the feature remains.
- **Verification:** Run notification unit tests, platform permission/manual
  tests, background/foreground delivery checks, and `flutter analyze`; use
  platform-specific build environments. Flutter SDK unavailable here; not run.

### TASK-R12 — Remove dead code, normalize naming, and improve maintainability

- **Paths:** all `remake/lib/**/*.dart`, especially `observer.dart`,
  `presentation/page/test*.dart`, `constant/endpoint.dart`, `common/extension`,
  `common/style/colors`, `data/datasource/notifications.dart`, and comments.
- **Evidence:** There are TODO comments in the observer, unconditional `print`
  calls in observer/notifications/home, empty `initState`, empty BLoC handlers,
  a no-op reminder method, placeholder `test1/2/3` pages, an unused `addTask`
  route value, and repeated generated-style comments in Indonesian. Naming has
  `TaskModels`, `TasksRepositoryImpl`, `UpdateTasksEvemts`, `_tittleController`,
  and mismatched `_Page3State` classes. The `random` color helper and some
  constants have no observed production use.
- **Target pattern:** Apply one English naming/style convention, correct event,
  controller, state, and model names, remove or implement dead paths, replace
  TODOs with tracked work or code, and make analyzer lints meaningful. Keep
  comments focused on non-obvious decisions rather than narrating each line.
  Preserve behavior while renaming, with compatibility shims only where an
  external API requires them.
- **Risk:** Low to medium; symbol renames are mechanically safe inside the
  package but can affect generated or external references.
- **Complexity:** M.
- **Order/dependencies:** After the functional slices, especially R07-R11, so
  dead-code decisions are based on the final feature set. Can be performed in
  small cleanup commits between slices.
- **Acceptance criteria:** No unexplained TODO, debug print, empty handler, or
  placeholder production route remains; all remaining public symbols have
  intentional names; unused imports/files/dependencies are removed; comments
  and documentation are in English; analyzer warnings are resolved or
  explicitly justified.
- **Verification:** Run `dart format`/`flutter format` as appropriate,
  `flutter analyze`, `flutter test`, and inspect the final unused-code/dependency
  report. Flutter SDK unavailable here; not run.

### TASK-R13 — Release gates and documentation closeout

- **Paths:** `README.md`, `remake/README.md`, `AGENTS.md`, relevant `agents/`
  context files, `remake/pubspec.yaml`, platform host configuration, CI/release
  documentation if present.
- **Evidence:** The root README claims real-time sync and offline support but
  has incomplete setup instructions. The package README is generic starter
  content. `AGENTS.md` correctly notes that Flutter commands are unverified,
  but the selective loading table did not previously include this plan.
- **Target pattern:** Publish one accurate setup/run/test/build guide, record
  the supported toolchain and Firebase configuration location without secrets,
  state the offline/sync and messaging behavior that is actually implemented,
  and keep context files aligned with verified architecture. Add release gates
  for dependency lockfile review, analyzer, unit/widget/integration tests,
  asset validation, and platform smoke checks.
- **Risk:** Low for documentation; medium if release automation exposes
  previously untested platform configuration.
- **Complexity:** S/M.
- **Order/dependencies:** Final slice after R01-R12 and any product decisions.
- **Acceptance criteria:** A new contributor can identify `remake/` as the
  package root, configure Firebase by documented location/name, run the
  supported verification commands, and understand current feature limits.
  README claims match tested behavior. Architecture and known-issues context
  files distinguish current behavior, verified facts, and proposals.
- **Verification:** Follow the documentation from a clean checkout, run the
  full Flutter verification matrix, inspect `git diff` for secrets and stale
  paths, and record results. Flutter SDK unavailable here; only documentation
  consistency can be checked in this environment.

## Cross-slice dependency order

Recommended delivery order is:

`TASK-R01` → `TASK-R02` baseline → `TASK-R03` → `TASK-R04` → `TASK-R05` →
`TASK-R06` → `TASK-R07` → (`TASK-R08` and `TASK-R09`) → `TASK-R10` completion
gate → `TASK-R11` → `TASK-R12` → `TASK-R13`.

Testing work in TASK-R10 should start as soon as R03/R06 seams exist and should
be delivered continuously, rather than postponed until the end. A decision to
remove messaging can close TASK-R11 earlier; a decision to keep it requires its
platform verification before release.

TASK-005 / R07 (2026-12-14): CRUD handlers implemented; guarded emit.forEach
owns the repository listener and cancels on close. Writes no longer dispatch
get events. Compatibility streams derive from BLoC states, avoiding extra
repository listeners. Empty lists succeed. Earlier evidence is historical.
Concurrent write ordering, UI state retention and lifecycle tests remain
follow-up work. Flutter SDK validation unavailable.

TASK-006 / R10 (2026-12-14): Partially complete. Template test replaced with 15 cases in three files covering entities, fake-repository use cases, model mapping and CRUD BLoC states, empty snapshots, errors, recovery and cancellation. Existing flutter_test only; no Firebase initialization. Flutter SDK unavailable: analysis and tests unverified. Document snapshots, repository contracts, DI, widgets, navigation, integration and CI coverage remain open. Earlier template-test evidence is historical.

TASK-007 / R08 (2026-12-14): Partially complete. Task page and BLoC now live under presentation/task; imports updated. Analytics, calendar and profile pages have feature names and explicit unavailable messages; existing URLs remain. Shell selected index and goBranch are wired. MyApp owns and disposes one router per app state. Removed unused add-task endpoint; modal creation remains. Home composition and compatibility streams remain unchanged. Route/widget tests, Flutter analysis and platform navigation/state-restoration checks remain pending (SDK unavailable).

TASK-008 / R09 (2026-12-14): Partially complete. Palette fields are immutable constants; Lexend is applied at theme level; task page debug prints removed. Form consolidation, lifecycle/validation, selected values, accessibility, completion/delete wiring and visual verification remain open. Flutter SDK unavailable; analysis and tests not run.

TASK-009 / R11 (2026-12-14): Remote messaging removed from bootstrap; token retrieval, logging and unsafe background handler removed. Reminders explicitly deferred behind domain ReminderService and data UnavailableReminderService (false means unavailable, no schedules retained). Pure UTC deadline policy excludes past/equal instants and preserves subsecond precision; tests added but not run. No task lifecycle integration or product delivery guarantee. See agents/messaging.md for verification gates.

TASK-010 / R12 docs and CI subset (2026-12-14): Workflow added for analysis
and isolated tests in remake/. Analyzer strictness reviewed: Flutter Lints
retained without suppressions; strict casts/inference/raw types deferred until
SDK-backed audit. Both READMEs now document setup/run/test/build and limits.
Broader R12 cleanup and R13 release validation remain open. Flutter unavailable;
commands unverified and no passing CI result claimed.

TASK-012 / R13 (2026-12-14): Hygiene subset complete: root ignore coverage,
changelog/version policy and release checklist added. Existing version retained.
No additional dead Dart files confirmed; placeholders removed in TASK-007.
SDK, integration and platform release validation remain pending.
