-- Dayline / Task-Management Supabase foundation (Slice A)
-- Apply with Supabase CLI `supabase db push` or SQL editor after creating
-- the project (org workshop, ap-southeast-1). RLS on every user-data table.

create extension if not exists pgcrypto;
create extension if not exists citext;

do $$ begin
  create type public.workspace_role as enum ('owner','admin','project_lead','member','viewer');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.task_status as enum ('todo','in_progress','blocked','done','cancelled');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.task_priority as enum ('none','low','medium','high','urgent');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  avatar_url text,
  locale text not null default 'id' check (locale in ('id','en','ms')),
  timezone text not null default 'Asia/Jakarta',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email,'@',1)))
  on conflict (id) do nothing;
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  owner_id uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  role public.workspace_role not null default 'member',
  invited_by uuid references public.profiles(id),
  joined_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

create table if not exists public.workspace_invites (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  email citext not null,
  role public.workspace_role not null default 'member',
  token_hash text not null,
  expires_at timestamptz not null,
  accepted_at timestamptz,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now()
);

create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  platform text not null check (platform in ('android','ios','web')),
  fcm_token text not null,
  app_version text,
  timezone text,
  last_seen_at timestamptz not null default now(),
  unique (user_id, fcm_token)
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id),
  workspace_id uuid references public.workspaces(id) on delete cascade,
  name text not null,
  description text,
  color text,
  icon text,
  status text not null default 'active' check (status in ('active','archived')),
  position int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id),
  workspace_id uuid references public.workspaces(id) on delete cascade,
  name text not null,
  color text,
  created_at timestamptz not null default now()
);

create table if not exists public.tags (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id),
  workspace_id uuid references public.workspaces(id) on delete cascade,
  name text not null,
  color text,
  created_at timestamptz not null default now()
);

create table if not exists public.milestones (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  name text not null,
  due_date date,
  completed_at timestamptz,
  position int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.recurrence_rules (
  id uuid primary key default gen_random_uuid(),
  mode text not null check (mode in ('schedule','completion')),
  freq text not null check (freq in ('daily','weekly','monthly','yearly')),
  interval int not null default 1 check (interval > 0),
  by_weekday int[],
  month_day int,
  month_end_policy text not null default 'clamp' check (month_end_policy in ('clamp','skip')),
  ends_at timestamptz,
  count int,
  timezone text not null default 'Asia/Jakarta',
  created_at timestamptz not null default now()
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id),
  workspace_id uuid references public.workspaces(id) on delete cascade,
  project_id uuid references public.projects(id) on delete set null,
  category_id uuid references public.categories(id) on delete set null,
  milestone_id uuid references public.milestones(id) on delete set null,
  parent_task_id uuid references public.tasks(id) on delete cascade,
  assignee_id uuid references public.profiles(id),
  recurrence_rule_id uuid references public.recurrence_rules(id) on delete set null,
  occurrence_key text,
  title text not null,
  description text,
  status public.task_status not null default 'todo',
  priority public.task_priority not null default 'none',
  is_important bool not null default false,
  planned_date date,
  planned_time time,
  deadline_at timestamptz,
  completed_at timestamptz,
  cancelled_at timestamptz,
  archived_at timestamptz,
  trashed_at timestamptz,
  position int not null default 0,
  version int not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (recurrence_rule_id, occurrence_key)
);

create table if not exists public.task_tags (
  task_id uuid not null references public.tasks(id) on delete cascade,
  tag_id uuid not null references public.tags(id) on delete cascade,
  primary key (task_id, tag_id)
);

create table if not exists public.checklist_items (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  title text not null,
  is_done bool not null default false,
  position int not null default 0,
  completed_at timestamptz,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.task_dependencies (
  task_id uuid not null references public.tasks(id) on delete cascade,
  depends_on_task_id uuid not null references public.tasks(id) on delete cascade,
  primary key (task_id, depends_on_task_id),
  check (task_id <> depends_on_task_id)
);

create table if not exists public.task_comments (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  author_id uuid not null references public.profiles(id),
  body text not null,
  created_at timestamptz not null default now(),
  edited_at timestamptz,
  deleted_at timestamptz
);

create table if not exists public.task_activity (
  id bigint generated always as identity primary key,
  task_id uuid not null references public.tasks(id) on delete cascade,
  actor_id uuid references public.profiles(id),
  action text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.attachments (
  id uuid primary key default gen_random_uuid(),
  task_id uuid references public.tasks(id) on delete cascade,
  comment_id uuid references public.task_comments(id) on delete cascade,
  uploader_id uuid not null references public.profiles(id),
  bucket text not null default 'task-attachments',
  path text not null,
  file_name text not null,
  mime_type text,
  size_bytes bigint,
  created_at timestamptz not null default now()
);

create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  task_id uuid not null references public.tasks(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  remind_at timestamptz not null,
  offset_minutes int,
  channel text not null default 'local' check (channel = 'local'),
  delivered_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null,
  task_id uuid references public.tasks(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete cascade,
  actor_id uuid references public.profiles(id),
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.focus_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  task_id uuid references public.tasks(id) on delete set null,
  started_at timestamptz not null,
  ended_at timestamptz,
  planned_minutes int not null default 25,
  completed bool not null default false,
  kind text not null default 'pomodoro' check (kind in ('pomodoro','short_break','long_break'))
);

create table if not exists public.habits (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  color text,
  schedule jsonb not null default '{}'::jsonb,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.habit_logs (
  habit_id uuid not null references public.habits(id) on delete cascade,
  log_date date not null,
  count int not null default 1,
  primary key (habit_id, log_date)
);

create table if not exists public.goals (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete cascade,
  title text not null,
  target_date date,
  status text not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete cascade,
  title text not null default '',
  body text not null default '',
  pinned bool not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.templates (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  workspace_id uuid references public.workspaces(id) on delete cascade,
  name text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists tasks_owner_status_idx on public.tasks(owner_id, status) where deleted_at is null;
create index if not exists tasks_workspace_status_idx on public.tasks(workspace_id, status) where deleted_at is null;
create index if not exists tasks_assignee_status_idx on public.tasks(assignee_id, status) where deleted_at is null;
create index if not exists tasks_project_position_idx on public.tasks(project_id, position);
create index if not exists tasks_planned_idx on public.tasks(planned_date);
create index if not exists tasks_deadline_idx on public.tasks(deadline_at);
create index if not exists tasks_updated_idx on public.tasks(updated_at);
create index if not exists task_activity_task_idx on public.task_activity(task_id, created_at desc);
create index if not exists notifications_user_idx on public.notifications(user_id, read_at, created_at desc);
create index if not exists workspace_members_user_idx on public.workspace_members(user_id);

-- Helpers
create or replace function public.is_workspace_member(ws uuid)
returns bool language sql stable security definer set search_path = public as $$
  select ws is not null and exists (
    select 1 from public.workspace_members
    where workspace_id = ws and user_id = auth.uid()
  );
$$;

create or replace function public.workspace_role(ws uuid)
returns public.workspace_role language sql stable security definer set search_path = public as $$
  select role from public.workspace_members
  where workspace_id = ws and user_id = auth.uid();
$$;

create or replace function public.can_view_task(t public.tasks)
returns bool language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and (
    (t.workspace_id is null and t.owner_id = auth.uid())
    or public.is_workspace_member(t.workspace_id)
  );
$$;

create or replace function public.can_edit_task(t public.tasks)
returns bool language sql stable security definer set search_path = public as $$
  select auth.uid() is not null and (
    (t.workspace_id is null and t.owner_id = auth.uid())
    or public.workspace_role(t.workspace_id) in ('owner','admin','project_lead')
    or (public.workspace_role(t.workspace_id) = 'member'
        and (t.assignee_id = auth.uid() or t.owner_id = auth.uid()))
  );
$$;

-- RLS
alter table public.profiles enable row level security;
alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.workspace_invites enable row level security;
alter table public.devices enable row level security;
alter table public.projects enable row level security;
alter table public.categories enable row level security;
alter table public.tags enable row level security;
alter table public.milestones enable row level security;
alter table public.recurrence_rules enable row level security;
alter table public.tasks enable row level security;
alter table public.task_tags enable row level security;
alter table public.checklist_items enable row level security;
alter table public.task_dependencies enable row level security;
alter table public.task_comments enable row level security;
alter table public.task_activity enable row level security;
alter table public.attachments enable row level security;
alter table public.reminders enable row level security;
alter table public.notifications enable row level security;
alter table public.focus_sessions enable row level security;
alter table public.habits enable row level security;
alter table public.habit_logs enable row level security;
alter table public.goals enable row level security;
alter table public.notes enable row level security;
alter table public.templates enable row level security;

drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles for select
  using (id = auth.uid() or exists (
    select 1 from public.workspace_members mine
    join public.workspace_members theirs
      on theirs.workspace_id = mine.workspace_id
    where mine.user_id = auth.uid() and theirs.user_id = profiles.id));
drop policy if exists profiles_update on public.profiles;
create policy profiles_update on public.profiles for update
  using (id = auth.uid()) with check (id = auth.uid());

drop policy if exists workspaces_all on public.workspaces;
create policy workspaces_all on public.workspaces for all
  using (owner_id = auth.uid() or public.is_workspace_member(id))
  with check (owner_id = auth.uid());

drop policy if exists workspace_members_select on public.workspace_members;
create policy workspace_members_select on public.workspace_members for select
  using (public.is_workspace_member(workspace_id));
drop policy if exists workspace_members_write on public.workspace_members;
create policy workspace_members_write on public.workspace_members for all
  using (public.workspace_role(workspace_id) in ('owner','admin'))
  with check (public.workspace_role(workspace_id) in ('owner','admin'));

drop policy if exists workspace_invites_admin on public.workspace_invites;
create policy workspace_invites_admin on public.workspace_invites for all
  using (public.workspace_role(workspace_id) in ('owner','admin'))
  with check (public.workspace_role(workspace_id) in ('owner','admin'));

drop policy if exists devices_own on public.devices;
create policy devices_own on public.devices for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Personal-or-workspace tables share one pattern.
do $$
declare t text;
begin
  foreach t in array array['projects','categories','tags','goals','notes','templates']
  loop
    execute format('drop policy if exists %I_all on public.%I', t, t);
    execute format(
      'create policy %I_all on public.%I for all '
      'using ((workspace_id is null and owner_id = auth.uid()) or public.is_workspace_member(workspace_id)) '
      'with check ((workspace_id is null and owner_id = auth.uid()) or public.workspace_role(workspace_id) in (''owner'',''admin'',''project_lead'',''member''))',
      t, t);
  end loop;
end $$;

drop policy if exists milestones_all on public.milestones;
create policy milestones_all on public.milestones for all
  using (exists (select 1 from public.projects p where p.id = project_id
    and ((p.workspace_id is null and p.owner_id = auth.uid())
      or public.is_workspace_member(p.workspace_id))))
  with check (exists (select 1 from public.projects p where p.id = project_id
    and ((p.workspace_id is null and p.owner_id = auth.uid())
      or public.workspace_role(p.workspace_id) in ('owner','admin','project_lead','member'))));

drop policy if exists recurrence_rules_all on public.recurrence_rules;
create policy recurrence_rules_all on public.recurrence_rules for all
  using (auth.uid() is not null) with check (auth.uid() is not null);

drop policy if exists tasks_select on public.tasks;
create policy tasks_select on public.tasks for select
  using (public.can_view_task(tasks));
drop policy if exists tasks_insert on public.tasks;
create policy tasks_insert on public.tasks for insert
  with check (owner_id = auth.uid() and (
    workspace_id is null
    or public.workspace_role(workspace_id) in ('owner','admin','project_lead','member')));
drop policy if exists tasks_update on public.tasks;
create policy tasks_update on public.tasks for update
  using (public.can_edit_task(tasks)) with check (public.can_edit_task(tasks));
drop policy if exists tasks_delete on public.tasks;
create policy tasks_delete on public.tasks for delete
  using (owner_id = auth.uid()
    or public.workspace_role(workspace_id) in ('owner','admin'));

do $$
declare t text;
begin
  foreach t in array array['task_tags','checklist_items','task_dependencies','attachments']
  loop
    execute format('drop policy if exists %I_all on public.%I', t, t);
  end loop;
end $$;

create policy task_tags_all on public.task_tags for all
  using (exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t)))
  with check (exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_task(t)));
create policy checklist_items_all on public.checklist_items for all
  using (exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t)))
  with check (exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_task(t)));
create policy task_dependencies_all on public.task_dependencies for all
  using (exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t)))
  with check (exists (select 1 from public.tasks t where t.id = task_id and public.can_edit_task(t)));
create policy attachments_all on public.attachments for all
  using (task_id is null or exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t)))
  with check (uploader_id = auth.uid());

drop policy if exists task_comments_select on public.task_comments;
create policy task_comments_select on public.task_comments for select
  using (exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t)));
drop policy if exists task_comments_insert on public.task_comments;
create policy task_comments_insert on public.task_comments for insert
  with check (author_id = auth.uid()
    and exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t))
    and public.workspace_role((select workspace_id from public.tasks where id = task_id)) is distinct from 'viewer');
drop policy if exists task_comments_update on public.task_comments;
create policy task_comments_update on public.task_comments for update
  using (author_id = auth.uid()) with check (author_id = auth.uid());
drop policy if exists task_comments_delete on public.task_comments;
create policy task_comments_delete on public.task_comments for delete
  using (author_id = auth.uid());

drop policy if exists task_activity_select on public.task_activity;
create policy task_activity_select on public.task_activity for select
  using (exists (select 1 from public.tasks t where t.id = task_id and public.can_view_task(t)));

drop policy if exists reminders_own on public.reminders;
create policy reminders_own on public.reminders for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists notifications_own on public.notifications;
create policy notifications_own on public.notifications for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists focus_sessions_own on public.focus_sessions;
create policy focus_sessions_own on public.focus_sessions for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
drop policy if exists habits_own on public.habits;
create policy habits_own on public.habits for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists habit_logs_own on public.habit_logs;
create policy habit_logs_own on public.habit_logs for all
  using (exists (select 1 from public.habits h where h.id = habit_id and h.owner_id = auth.uid()))
  with check (exists (select 1 from public.habits h where h.id = habit_id and h.owner_id = auth.uid()));

-- Storage buckets (avatars public read, attachments private)
insert into storage.buckets (id, name, public)
values ('avatars','avatars',true), ('task-attachments','task-attachments',false)
on conflict (id) do nothing;

drop policy if exists avatars_read on storage.objects;
create policy avatars_read on storage.objects for select
  using (bucket_id = 'avatars');
drop policy if exists avatars_write on storage.objects;
create policy avatars_write on storage.objects for all
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
drop policy if exists task_attachments_rw on storage.objects;
create policy task_attachments_rw on storage.objects for all
  using (bucket_id = 'task-attachments' and auth.uid() is not null)
  with check (bucket_id = 'task-attachments' and auth.uid() is not null);

-- Realtime scope
alter publication supabase_realtime add table public.tasks;
alter publication supabase_realtime add table public.task_comments;
alter publication supabase_realtime add table public.notifications;
alter publication supabase_realtime add table public.workspace_members;
