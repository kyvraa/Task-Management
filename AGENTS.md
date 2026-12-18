# Task Management

Public Flutter task app with Firebase Firestore real-time sync. The Flutter package lives in the repository root and is named `task_management`.

## Stack and architecture

- Flutter / Dart 3 (`>=3.4.0 <4.0.0`); dependencies and assets are declared in `pubspec.yaml`.
- Firebase Core, Cloud Firestore and Messaging; `flutter_bloc` for presentation state, `get_it` for dependency injection, and `go_router` for routing.
- Existing code uses clean-architecture-like `core`, `data`, `domain`, and `presentation` layers following the thesis-mobile layout: screens in `presentation/views/<feature>/`, BLoC/Cubit in `presentation/viewmodel/<feature>/`, shared UI in `presentation/components/`, routes in `presentation/routes/`, themes in `presentation/themes/`, entities in `domain/entities/<feature>/`, contracts in `domain/repositories/`, use cases in `domain/usecases/`, implementations in `data/repositories/<feature>/` and `data/datasources/{local,remote}/`.
- Supported platform directories are present at the repository root for Android, iOS, Linux, macOS, web, and Windows.

## Essential rules

- Work on the assigned task branch. Never commit to `main`; do not switch branches, commit, or push unless explicitly requested.
- Do not add secrets or Firebase configuration values to source control, documentation, logs, or examples. Refer to configuration by location/name only.
- Write and maintain repository documentation in English.
- Keep changes within the requested scope. The Flutter app is located at the repository root; run package commands there.
- Preserve the existing BLoC flow unless a task explicitly changes it. Keep data access in data, business contracts in domain, and UI/state orchestration in presentation.
- Load only the context file needed for the task, using the table below.

## Verification commands

Flutter SDK is unavailable on this VM; every command below is documented but **not verified here**. Run from the repository root when an SDK is available.

| Purpose | Command |
|---|---|
| Resolve dependencies | `flutter pub get` |
| Static analysis | `flutter analyze` |
| Tests | `flutter test` |
| Run | `flutter run` |
| Build | `flutter build <platform>` |

## Selective context loading

| Task | Read |
|---|---|
| General project scope and stack | `agents/project-context.md` |
| Layer boundaries or architecture changes | `agents/architecture.md`, `agents/repository-map.md` |
| Dart style and code changes | `agents/conventions.md` |
| Task and Firestore behavior | `agents/domain.md` |
| Local commands or release workflow | `agents/workflows.md` |
| Known cleanup and constraints | `agents/known-issues.md` |
| Prior architectural choices | `agents/decisions.md` |
| Comprehensive refactor planning | `agents/refactor-plan.md` |

## Context maintenance

Update the relevant `agents/` file in the same change when verified architecture, domain behavior, conventions, workflows, or known issues change. Keep claims specific and checkable; distinguish current behavior from proposals and unverified commands. Remove stale paths and facts rather than copying them forward. Add recorded decisions with their date and rationale; do not present proposals as accepted decisions.
