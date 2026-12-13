# Repository map

| Path | Role |
|---|---|
| `README.md` | Repository-level project entry documentation |
| `remake/` | Flutter package root (`name: remake`) |
| `remake/pubspec.yaml` | SDK range, dependencies, assets, and font declaration |
| `remake/lib/main.dart` | App entry point |
| `remake/lib/injection.dart` | GetIt dependency registration |
| `remake/lib/observer.dart` | BLoC observer integration |
| `remake/lib/data/` | Data sources, models, and repository implementation |
| `remake/lib/domain/` | Task entity, repository contract, and use cases |
| `remake/lib/presentation/` | BLoC, routes, pages, views, and presentation config |
| `remake/lib/core/` | Shared data-state and use-case abstractions |
| `remake/lib/common/` | Components, extensions, and styles |
| `remake/lib/constant/` | Constants |
| `remake/test/` | Flutter tests; quick check found `widget_test.dart` |
| `remake/android/`, `ios/`, `linux/`, `macos/`, `web/`, `windows/` | Platform host projects |

This map is intentionally concise. Check the live tree before relying on files beyond the listed entry points.

Task presentation resides in remake/lib/presentation/task/ (pages and bloc). Analytics, calendar and profile each own a named page folder; centralized routes remain in presentation/config/route.dart.
