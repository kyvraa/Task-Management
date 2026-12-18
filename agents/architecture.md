# Architecture

The Flutter package is the repository root. Its `lib/` tree is clean-architecture-like, with data access, domain contracts/use cases, and presentation separated by folder.

## Current responsibilities

- `data/`: data sources, models, and repository implementation.
- `domain/`: task entity, repository contract, task use cases, and the presentation-facing account session contract (`account_session.dart`).
- `presentation/`: BLoC state/events, pages, views, routes, and presentation configuration. Presentation reads account state through the domain session contract, never through `data/session.dart`.
- `core/`: reusable data-state and use-case abstractions.
- `common/` and `constant/`: shared widgets, styling, extensions, and constants.
- `injection.dart`: Injectable entry point for generated GetIt registrations; `main.dart` starts the app; `observer.dart` defines BlocObserver integration.

Prefer dependencies flowing from presentation toward domain contracts and from data implementations toward domain contracts. Keep Firebase details out of domain types. Confirm actual imports and behavior before changing boundaries; this summary is based on the repository map, not an exhaustive source audit.

## Direction

The owner favors MVVM/clean layering. The current presentation state management is BLoC. Treat MVVM alignment as a proposal until an implementation decision and migration are recorded. Avoid a broad restructuring when a bounded change can preserve clarity.
TaskEntities, TaskData, TaskModels and TaskModelsData use Freezed and generated JSON codecs. Firestore uses the data models with epoch milliseconds. Injectable annotations define lifetimes in lib/injection.config.dart. TaskBloc queues writes per event type and drops duplicate subscription requests while the stream is active.

TASK-026 Batch 2 adds a plain `TaskMetadata` value object on `TaskEntities`/`TaskModels` for lifecycle and scheduling fields (status flags, history, checklist, project/category/tag IDs, archive/trash). The Freezed sources and their generated files were updated together by hand because the Flutter/Dart SDK is unavailable on this VM; regenerate with `build_runner` before release.
