# Firestore document model

## Current storage

DataServices watches the entire root collection `task`. TaskModels uses the document ID, even when the stored id is null. Each document contains complete (boolean), priority (low, medium or high) and an embedded task map with title, dateTime (epoch milliseconds), optional recurrence and monthlyDay. Filtering and aggregation happen locally. This stream needs no composite index. The client has no authenticated owner scope. Local reminders are derived from snapshots.

## Proposed owner-scoped collections

Use users/{uid} and sibling subcollections tasks, categories and reminders under that document. Keys below are document IDs. All references resolve within the same user. Keep the embedded task map to preserve the current reader. The diagram flattens its fields for readability.

```mermaid
erDiagram
    users ||--o{ tasks : owns
    users ||--o{ categories : defines
    users ||--o{ reminders : schedules
    categories |o--o{ tasks : groups
    tasks ||--o| reminders : triggers
    tasks |o--o| tasks : precedes
    users {
        string uid PK
        string displayName
        bool remindersEnabled
    }
    tasks {
        string taskId PK
        string categoryId FK "optional"
        string predecessorId FK "optional"
        bool complete
        string priority
        string title
        int dateTime
        string recurrence "optional"
        int monthlyDay "optional 1 to 31"
    }
    categories {
        string categoryId PK
        string name
    }
    reminders {
        string taskId PK,FK
        timestamp fireAt
        bool enabled
    }
```

Use one replaceable reminder per occurrence. Update it with due-date changes and remove it on completion or deletion. Reopening can restore a future reminder. Clear category IDs before category removal. Keep generated occurrences independent when deleting a predecessor and clear orphan links. Account removal must explicitly clean up subcollections.

## Proposed collection indexes

| Query within one user | Fields in order |
|---|---|
| Calendar range by due time | task.dateTime ASC (single) |
| Pending or overdue by deadline | complete ASC, task.dateTime ASC |
| Pending in category | categoryId ASC, complete ASC, task.dateTime ASC |
| Pending by priority and deadline | priority ASC, complete ASC, task.dateTime ASC |
| Upcoming enabled reminders | enabled ASC, fireAt ASC |
| Category list | name ASC (single) |

Add composites only when the corresponding server queries ship. Keep title substring search local.

## Owner-only rules outline

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      function owner() { return request.auth != null && request.auth.uid == uid; }
      allow get, create, update, delete: if owner();
      match /tasks/{id} { allow read, write: if owner(); }
      match /categories/{id} { allow read, write: if owner(); }
      match /reminders/{id} { allow read, write: if owner(); }
    }
  }
}
```

This proposal denies unmatched paths including legacy task documents. Before rollout, validate allowed fields, types, recurrence values and same-owner references on writes. Test owner CRUD, foreign reads and writes, anonymous access, list queries and successor transactions in the emulator. Introduce authentication first. Back up legacy data, migrate only records with verified ownership, quarantine ambiguous records and reconcile counts before switching clients. Retain a restricted backup for rollback. No rules or indexes were deployed.
