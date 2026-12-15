# Architecture

The Flutter package is the repository root. Its `lib/` tree is clean-architecture-like, with data access, domain contracts/use cases, and presentation separated by folder.

## Current responsibilities

- `data/`: data sources, models, and repository implementation.
- `domain/`: task entity, repository contract, and task use cases.
- `presentation/`: BLoC state/events, pages, views, routes, and presentation configuration.
- `core/`: reusable data-state and use-case abstractions.
- `common/` and `constant/`: shared widgets, styling, extensions, and constants.
- `injection.dart`: GetIt dependency registration; `main.dart` starts the app; `observer.dart` defines BlocObserver integration.

Prefer dependencies flowing from presentation toward domain contracts and from data implementations toward domain contracts. Keep Firebase details out of domain types. Confirm actual imports and behavior before changing boundaries; this summary is based on the repository map, not an exhaustive source audit.

## Direction

The owner favors MVVM/clean layering. The current presentation state management is BLoC. Treat MVVM alignment as a proposal until an implementation decision and migration are recorded. Avoid a broad restructuring when a bounded change can preserve clarity.
