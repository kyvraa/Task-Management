# Firestore document model

TASK-024 uses users/{uid}/tasks and workspaces/{team}/tasks. The path defines the list. Personal documents carry ownerId equal to uid and null workspaceId. Workspace documents carry null ownerId and workspaceId equal to team. Both keep the embedded task map, use the document ID and exclude trashed records from active views. Productivity uses sibling productivity collections. Workspace history is private to the current member under workspaces/{team}/members/{uid}/productivity and requires current membership. Workspace documents require a trusted provisioner to set ownerId and members including the owner. Never reuse deleted workspace IDs because subcollections survive deletion.

Device guests use Hive. Explicit import creates a personal task and users/{uid}/imports/{guestId} receipt in one transaction. Keep receipts after moves and trash. Imports leave guest copies intact. Changes to previously imported guest copies do not sync.

## Rollout and legacy review

Enable email/password authentication and validate firestore.rules in an emulator before deploying. Exercise foreign and anonymous access, owner CRUD, forged scope fields, membership removal, concurrent import, offline account switching and recurrence. No deployment or emulator run has occurred here.

The old task and productivity collections are denied by omission. Keep them restricted for review. Back up first. A trusted administrator must independently verify a unique owner using authenticated creation records. Never infer ownership from editable document fields, repository ownership or login order. For each verified task, use an administrative transaction to create users/{verifiedUid}/tasks/legacy_{sourceId} with normalized scope and a migration receipt keyed by source ID. Skip existing receipts. Hold missing or conflicting evidence and destination collisions for review. Reconcile counts and retain the restricted backup. No legacy records have been migrated.

The administrative helper tool/migrate_legacy.mjs accepts an initialized Admin Firestore instance. Supply trusted ownershipProofs/{sourceId} records with verified set to true, an evidenceId, a single UID in owners and sourceVersion matching the source update timestamp. Restrict this evidence to independent reviewers. The helper writes legacyReview or legacyReceipts and leaves sources untouched.
