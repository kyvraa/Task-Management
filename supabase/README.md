# Supabase — Dayline / Task-Management

Status: foundation migration ready, project not created yet (needs user login).

## Create the project (user step)

1. Log in at https://supabase.com/dashboard with the existing account
   (org `workshop`, same account as Hotelin/muslimify). Password/MFA stay
   with the user.
2. New project: name `task-management` (or `dayline`), region
   `ap-southeast-1` (Singapore), Free plan. Generate a strong database
   password and store it in a password manager / Secure Vault — never in
   chat or git.
3. Project Settings → API: copy Project URL and publishable/anon key into a
   local `.env` (gitignored, chmod 600) based on `.env.example`, or pass via
   `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
   Service-role key stays server-side only (Edge Functions / migration).
4. Apply schema: SQL Editor → paste
   `migrations/20261218000000_dayline_foundation.sql` → Run.
   (Or Supabase CLI: `supabase link --project-ref <ref>` then
   `supabase db push`.)
5. Auth → Providers: enable Email. Google is optional (needs OAuth config).
6. Smoke test: sign up in the app, confirm a `profiles` row appears
   (trigger), create a personal task, confirm a second account cannot read
   it. Also create a workspace: the owner must appear in
   `workspace_members` with role `owner` (trigger) and be able to create a
   workspace project/task; a `viewer` member must not be able to delete
   workspace rows.

## What the migration creates

Tables per the migration plan (profiles, workspaces/members/invites,
devices, projects/categories/tags/milestones, tasks + tags/checklist/
dependencies/comments/activity/attachments, recurrence, reminders,
notifications, focus/habits/goals/notes/templates), RLS on every table,
`handle_new_user` profile trigger, storage buckets `avatars` (public read)
and `task-attachments` (private), Realtime on tasks/comments/notifications/
workspace_members.

Firebase stays only for FCM collaboration push; reminders are local.
Firestore/FirebaseAuth code removal happens after the data layer cutover
slice, once the project exists and keys are configured.

Storage upload paths must start with the uploader's user id
(`<auth.uid()>/<file>`) in both `avatars` and `task-attachments`; the
storage RLS policies enforce that prefix.
