# Dependency baseline — TASK-011 / R02

Audit: 2026-12-14. Documentation only.

| Package | Constraint | Locked |
|---|---|---|
| cloud_firestore | ^4.14.0 | 4.14.0 |
| firebase_core | ^2.24.2 | 2.24.2 |
| firebase_messaging | ^14.7.10 | 14.7.10 |
| flutter_bloc | ^8.1.5 | 8.1.5 |
| get_it | ^7.6.7 | 7.6.7 |
| go_router | ^13.2.0 | 13.2.0 |
| table_calendar | ^3.1.1 | 3.1.1 |
| lucide_icons | ^0.257.0 | 0.257.0 |
| equatable | ^2.0.5 | 2.0.5 |
| cupertino_icons | ^1.0.2 | 1.0.8 |
| flutter_lints (dev) | ^2.0.0 | 2.0.3 |

Manifest and lockfile Dart constraints: >=3.1.0 <4.0.0. Lockfile Flutter
constraint: >=3.13.0. Exact supported toolchain remains unverified. Flutter
and flutter_test are SDK dependencies; locked 0.0.0 is a placeholder.

Patch/minor updates within existing caret constraints are routine maintenance
candidates after release-note review, resolution, analysis, tests and platform
checks; they are not proven safe. For lucide_icons, only patches remain within
the caret range. Major upgrades and SDK changes require owner approval; R10
coverage remains a gate for broad majors. Resolve FlutterFire together, then
state/DI/router, then UI/lints. Review native minimum requirements, initialization,
Firestore APIs, shell navigation and analyzer changes. Messaging remains declared
despite bootstrap removal; retention/removal is a separate decision.

Major review thresholds: Firestore 5+, Core 3+, Messaging 15+, BLoC 9+,
GetIt 8+, GoRouter 14+, Calendar 4+, Equatable 3+, Cupertino Icons 2+,
Flutter Lints 3+. These thresholds do not claim every listed version exists.
Exact outdated majors and latest/resolvable targets remain unverified because
registry lookup was inconclusive. Capture Current, Upgradable, Resolvable and
Latest using flutter pub outdated before choosing published targets.

remake/lib/firebase_options.dart is absent and ignored by remake/.gitignore.
main.dart imports it and initializes Firebase with
DefaultFirebaseOptions.currentPlatform. Authorized local generated configuration
is required before startup can compile. Platform coverage and initialization
remain unverified; no configuration values are reproduced here.

Select an exact supported toolchain and review native requirements for all
intended hosts before upgrades. From remake/, run flutter pub outdated,
flutter pub get, flutter analyze, flutter test and representative Android/iOS/web
builds, plus intended desktop hosts. Review intentional lockfile changes.
Flutter SDK unavailable: none of these commands or builds ran. Dependency files
unchanged. R02 registry outdating, compatibility validation and upgrades remain open.
