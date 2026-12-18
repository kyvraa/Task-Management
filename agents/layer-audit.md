# Layer audit

**Task:** TASK-025  
**Branch:** `refactor/layer-audit`  
**Audit date:** 2026-12-16  
**Scope:** tracked Dart sources under `lib/`; import direction and layer responsibilities.

The audit checks four rules:

- Presentation must not import data sources or database/session implementations.
- Domain must stay free of Firebase, storage and Flutter UI dependencies.
- Data must map/persist values without owning business rules.
- `core/` and shared `common/` code must not depend on upper layers.

Flutter and Dart SDKs are unavailable on this VM. No analyzer, test or runtime
result is claimed.

## Findings

| # | Finding | Rule | Severity | Status |
|---|---|---|---|---|
| 1 | `presentation/guest.dart` and `presentation/profile/profile_page.dart` imported `data/session.dart` and read `AccountSession` directly. | Presentation must not touch data/DB | High | Fixed |
| 2 | `common/components/add/add.dart` imported `presentation/task/bloc/export.dart`, so shared UI depended on presentation. | Shared code must not depend on upper layers | Medium | Fixed |
| 3 | Domain use cases import `package:injectable/injectable.dart` for registration annotations. | Domain purity | Info | Accepted |
| 4 | Domain entities expose generic JSON codecs (`fromJson`/`toJson`) alongside Freezed-generated code. | Data mapping only | Info | Residual |
| 5 | `data/datasource/services.dart` decides recurring successors inside a transaction. | Data must not own business rules | Info | Compliant |
| 6 | `lib/main.dart` imports data, domain and presentation. | Layer direction | Info | Accepted |
| 7 | `lib/core/` contains only shared abstractions and imports no app layers. | Core shared only | None | Compliant |

### 1. Presentation imported the data session (fixed)

`GuestPage`, `SpaceTitle`, `SpaceActions` and `ProfilePage` imported
`lib/data/session.dart` to read account labels and switch workspace scope. That
file owns Firebase Auth, Firestore, Hive and device storage, so presentation was
reaching directly into data/DB.

Fix:

- Added the presentation-facing contracts in `lib/domain/account_session.dart`:
  `AccountSessionView`, `AccountSessionService` and `AccountSessionScope`.
- `lib/data/session.dart` now implements the contracts through
  `AccountSession` and `FirebaseAccountSessionService`.
- `lib/main.dart` binds the service into `AccountSessionScope` at bootstrap
  (composition root only).
- `guest.dart` and `profile_page.dart` import only the domain contract. The
  status text now uses `StreamBuilder` over a contract stream instead of the
  data `ValueNotifier`.

Data consumers (`DataServices`, `FirestoreJournal`, messaging) keep using the
concrete data session; presentation no longer does.

### 2. Shared add form depended on presentation (fixed)

`AddButton` dispatched `AddTasksEvents` through `TaskBloc`, coupling a
`common/` widget to presentation.

Fix: `AddButton` and `BottomNav` now accept a `void Function(TaskEntities)`
callback. `presentation/config/route.dart` supplies the callback and performs
the BLoC dispatch inside presentation. `common/` now depends only on Flutter and
domain entities.

### 3. Injectable annotations in domain (accepted)

`lib/domain/usecase/*.dart` carry `@injectable` metadata. This is DI wiring
metadata, not Firebase, storage or UI access; no domain file imports those. It is
recorded here as an accepted cross-cutting dependency rather than moved in this
slice.

### 4. JSON codecs on domain entities (residual)

`TaskEntities` and `TaskData` include generated `fromJson` codecs. They are
generic JSON helpers, not Firestore document mapping; Firestore serialization
stays in `lib/data/models/task_models.dart`. Removing them would require
regenerating Freezed/JSON files without an SDK, so this remains a documented
follow-up.

### 5. Recurrence orchestration in data (compliant)

`DataServices.transformTask` applies `successorFor` from
`domain/task/transitions.dart` inside a transaction. The business rule lives in
domain; data only reads the current document, applies the domain decision and
persists the result. No second copy of the rule was found in data.

### 6. Composition root (accepted)

`lib/main.dart` imports data, domain and presentation to initialize Firebase,
open local storage, bind the session service and construct the app. That is the
intended single composition point.

## Post-fix import checks

The following greps returned no results:

- `presentation/` importing `package:task_management/data/` or Firebase/Hive.
- `common/` importing `presentation/` or `data/`.
- `domain/` importing Firebase, Firestore, Hive, Flutter UI or `data/`.
- `data/` importing `presentation/`.
- `core/` importing any application layer.

All local imports/exports continue to use `package:task_management/...`, and new
public types and members carry `///` documentation.

## Verification limits

- No `flutter analyze`, `flutter test`, `flutter pub get` or build was run; the
  SDKs are absent.
- The changes are structural, but widget/runtime behavior for the callback and
  session stream is unverified until an SDK-backed check is possible.
