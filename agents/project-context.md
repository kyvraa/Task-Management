# Project context

Task-Management is a public Flutter task application with Firebase Firestore real-time synchronization. The actual Flutter package is the repository root, and its Dart package name is `task_management`.

## Stack

- Dart SDK constraint: `>=3.4.0 <4.0.0`.
- Firebase: `firebase_core`, `cloud_firestore`, `firebase_messaging`.
- App: `flutter_bloc`, `get_it`, `go_router`, `equatable`, `lucide_icons`, `table_calendar`.
- Lint and tests: `flutter_lints`, `flutter_test`.
- Icon and image asset directories are declared in `pubspec.yaml`; the image directory is absent from this checkout (see `known-issues.md`). Space Grotesk Regular/Medium/Bold TTF files and their OFL license live under `assets/fonts/` and are registered in `pubspec.yaml` for the Dayline redesign.

## Current shape

Code is organized into data, domain, and presentation layers with shared/core support. Presentation currently uses BLoC. MVVM/clean layering is the owner's direction; MVVM is a proposal for future alignment, not a description of the current implementation.

Platform folders exist for Android, iOS, Linux, macOS, web, and Windows. See `repository-map.md` for entry points and layer locations. No Firebase configuration values belong in context files.
