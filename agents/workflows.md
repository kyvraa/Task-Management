# Workflows

The Flutter package root is the repository root; execute Flutter and Dart package commands from there.

| Goal | Command |
|---|---|
| Resolve dependencies | `flutter pub get` |
| Analyze | `flutter analyze` |
| Run tests | `flutter test` |
| Launch a configured target | `flutter run` |
| Build a target | `flutter build <platform>` |

The Flutter SDK is not available on the current VM. These commands are documented for contributors but have not been verified here. Platform folders present in the package are Android, iOS, Linux, macOS, web, and Windows; build prerequisites vary by host platform.

Do not include Firebase secrets or configuration values in command examples. Consult project-owned setup documentation and local secure configuration when Firebase setup is required.

TASK-010 (2026-12-14): Flutter quality workflow added for push, PR and manual
runs from the repository root. Flutter 3.19.6 is an unverified baseline. CI supplies a
throwing Firebase import stub without configuration, analyzes with fatal infos
and warnings, then tests. Flutter Lints remains unsuppressed; strict language
modes await SDK audit. Branch protection and platform/emulator checks remain
separate. No local Flutter verification or passing CI result is claimed.

## Release checklist

TASK-012 / R13 (2026-12-14): hygiene prepared; release validation pending.

1. Review branch diff and dependency lockfile; keep pubspec.lock tracked. Confirm
   the toolchain against agents/dependency-baseline.md.
2. Maintain CHANGELOG.md under Unreleased. Select semantic versions:
   major for incompatible changes, minor for features, patch for fixes. Update
   version: x.y.z+build in pubspec.yaml; increase build beyond the last
   distributed build. Record build flag overrides. Date version notes when the
   release is confirmed. Existing 1.0.0+1 is retained, without publication claims.
3. From the repository root with Flutter installed, run flutter pub get, flutter analyze
   and flutter test. Resolve failures and review CI for the release revision.
4. Supply local Firebase configuration at README-documented locations. Validate
   icons/fonts in a build. Run emulator/integration checks for CRUD, empty/error
   states, navigation and offline/reconnect sync. Missing coverage remains an
   open release gate. Reminder scheduling is implemented but notification delivery,
   quiet-hour transitions and timezone changes remain device checks.
5. Run flutter build <platform> for each distribution target on a suitable host.
   Smoke-test startup, Firebase initialization and sync on representative devices.
6. Align README claims and changelog with results. Review diffs/artifacts for
   accidental configuration or generated output. Record revision, toolchain,
   commands, outcomes and platform limitations as release evidence.

Flutter is unavailable here; SDK checks remain unverified. Signing, credentials
and publishing remain separate work. Root ignore rules cover local configuration,
editor output, builds and coverage; they do not untrack existing files.
No additional dead Dart files confirmed; placeholders were removed in TASK-007.
Referenced helpers and observer are retained.
After flutter pub get, run dart run build_runner build --delete-conflicting-outputs from the root to regenerate Freezed, JSON and Injectable outputs before analysis and tests. TASK-023 generated these files in an isolated Dart package. The owner must regenerate with Flutter dependencies and refresh pubspec.lock.
