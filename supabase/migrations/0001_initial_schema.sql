-- Initial schema for scoolz (MVP: profiles, projects, tasks)
-- NOTE: Draft migration – not executed yet. Review RLS policies before applying.

-- 1. Profiles (1:1 linked to Supabase Auth users)
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null,
  created_at timestamptz not null default now()
);

-- 2. Projects
create table public.projects (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  owner_id uuid not null references public.profiles (id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Tasks
create table public.tasks (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  title text not null,
  description text,
  status text not null default 'todo'
    check (status in ('todo', 'in_progress', 'done')),
  priority text not null default 'medium'
    check (priority in ('low', 'medium', 'high')),
  assignee_id uuid references public.profiles (id) on delete set null,
  due_date date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes for common joins and filters
create index idx_projects_owner_id on public.projects (owner_id);
create index idx_tasks_project_id on public.tasks (project_id);
create index idx_tasks_assignee_id on public.tasks (assignee_id);
create index idx_tasks_status on public.tasks (status);

-- Row Level Security (enabled by default; all access denied until policies are added)
alter table public.profiles enable row level security;
alter table public.projects enable row level security;
alter table public.tasks enable row level security;

-- ---------------------------------------------------------------------------
-- RLS policy preparation (uncomment/adapt once Auth & team access rules are finalized)
-- ---------------------------------------------------------------------------
-- Example: users can read and update their own profile
-- create policy "profiles_select_own"
--   on public.profiles for select
--   to authenticated
--   using (auth.uid() = id);
--
-- create policy "profiles_update_own"
--   on public.profiles for update
--   to authenticated
--   using (auth.uid() = id)
--   with check (auth.uid() = id);
--
-- Example: project owners manage their own projects
-- (extend with a project_members table for multi-user HTL team access)
-- create policy "projects_select_owner"
--   on public.projects for select
--   to authenticated
--   using (auth.uid() = owner_id);
--
-- create policy "projects_insert_owner"
--   on public.projects for insert
--   to authenticated
--   with check (auth.uid() = owner_id);
--
-- create policy "projects_update_owner"
--   on public.projects for update
--   to authenticated
--   using (auth.uid() = owner_id)
--   with check (auth.uid() = owner_id);
--
-- create policy "projects_delete_owner"
--   on public.projects for delete
--   to authenticated
--   using (auth.uid() = owner_id);
--
-- Example: tasks scoped to projects owned by the current user
-- create policy "tasks_manage_project_owner"
--   on public.tasks for all
--   to authenticated
--   using (
--     exists (
--       select 1
--       from public.projects
--       where projects.id = tasks.project_id
--         and projects.owner_id = auth.uid()
--     )
--   )
--   with check (
--     exists (
--       select 1
--       from public.projects
--       where projects.id = tasks.project_id
--         and projects.owner_id = auth.uid()
--     )
--   );
