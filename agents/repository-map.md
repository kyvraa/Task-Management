# Repository map

| Path | Role |
|---|---|
| `README.md` | Repository-level project entry documentation |
| the repository root | Flutter package root (`name: task_management`) |
| `pubspec.yaml` | SDK range, dependencies, assets, and font declaration |
| `lib/main.dart` | App entry point |
| `lib/injection.dart` | GetIt dependency registration |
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

Task presentation resides in lib/presentation/task/ (pages and bloc). Analytics, calendar and profile each own a named page folder; centralized routes remain in presentation/config/route.dart.
