-- ScopeDesk: initial multi-tenant schema
-- Apply this in a new Supabase project's SQL Editor only after reviewing it.
-- All operational tables are workspace-scoped and protected by Row Level Security.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 120),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  unique (id, created_by)
);

create table if not exists public.workspace_members (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member')),
  joined_at timestamptz not null default now(),
  primary key (workspace_id, user_id)
);

create or replace function public.is_workspace_member(target_workspace uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.workspace_members wm
    where wm.workspace_id = target_workspace and wm.user_id = auth.uid()
  );
$$;

create or replace function public.is_workspace_admin(target_workspace uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.workspace_members wm
    where wm.workspace_id = target_workspace
      and wm.user_id = auth.uid()
      and wm.role in ('owner','admin')
  );
$$;

create or replace function public.add_workspace_owner()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.workspace_members(workspace_id, user_id, role)
  values (new.id, new.created_by, 'owner')
  on conflict (workspace_id, user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists workspace_owner_membership on public.workspaces;
create trigger workspace_owner_membership
after insert on public.workspaces
for each row execute function public.add_workspace_owner();

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  name text not null check (length(trim(name)) between 1 and 180),
  company text,
  email text,
  phone text,
  status text not null default 'active' check (status in ('active','archived')),
  notes text,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id)
);

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  client_id uuid not null,
  name text not null check (length(trim(name)) between 1 and 180),
  summary text,
  status text not null default 'planning' check (status in ('planning','active','paused','completed','archived')),
  start_date date,
  due_date date,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id),
  foreign key (client_id, workspace_id) references public.clients(id, workspace_id) on delete restrict
);

create table if not exists public.requirements (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  project_id uuid not null,
  code text not null,
  title text not null check (length(trim(title)) between 1 and 220),
  description text not null,
  category text not null default 'other',
  priority text not null default 'medium' check (priority in ('low','medium','high','critical')),
  status text not null default 'draft' check (status in ('draft','needs_review','confirmed','blocked','retired')),
  version integer not null default 1 check (version > 0),
  source text,
  created_by uuid not null default auth.uid() references auth.users(id),
  updated_by uuid default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id),
  unique (project_id, code),
  foreign key (project_id, workspace_id) references public.projects(id, workspace_id) on delete cascade
);

create table if not exists public.requirement_versions (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  requirement_id uuid not null,
  version integer not null check (version > 0),
  snapshot jsonb not null,
  change_summary text,
  changed_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  unique (requirement_id, version),
  foreign key (requirement_id, workspace_id) references public.requirements(id, workspace_id) on delete cascade
);

create table if not exists public.change_requests (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  project_id uuid not null,
  requirement_id uuid,
  title text not null check (length(trim(title)) between 1 and 220),
  description text not null,
  reason text,
  impact_days numeric(8,2) not null default 0 check (impact_days >= 0),
  priority text not null default 'normal' check (priority in ('low','normal','urgent')),
  status text not null default 'pending' check (status in ('pending','approved','rejected','withdrawn')),
  requested_by uuid not null default auth.uid() references auth.users(id),
  reviewed_by uuid references auth.users(id),
  reviewed_at timestamptz,
  review_comment text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, workspace_id),
  foreign key (project_id, workspace_id) references public.projects(id, workspace_id) on delete cascade,
  foreign key (requirement_id, workspace_id) references public.requirements(id, workspace_id) on delete restrict
);

create table if not exists public.approvals (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  change_request_id uuid not null,
  decision text not null check (decision in ('approved','rejected')),
  comment text,
  reviewed_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  foreign key (change_request_id, workspace_id) references public.change_requests(id, workspace_id) on delete cascade
);

create table if not exists public.meeting_notes (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  project_id uuid not null,
  title text not null,
  meeting_at timestamptz not null,
  attendees text,
  notes text not null,
  created_by uuid not null default auth.uid() references auth.users(id),
  created_at timestamptz not null default now(),
  foreign key (project_id, workspace_id) references public.projects(id, workspace_id) on delete cascade
);

-- Append-only project activity. Client roles will be modelled separately if/when a portal is added.
create table if not exists public.project_activity (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  project_id uuid,
  actor_id uuid default auth.uid() references auth.users(id),
  event_type text not null,
  title text not null,
  detail text,
  before_data jsonb,
  after_data jsonb,
  created_at timestamptz not null default now(),
  foreign key (project_id, workspace_id) references public.projects(id, workspace_id) on delete cascade
);

-- Utility for updated_at timestamps.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists profiles_updated_at on public.profiles;
create trigger profiles_updated_at before update on public.profiles
for each row execute function public.set_updated_at();
drop trigger if exists clients_updated_at on public.clients;
create trigger clients_updated_at before update on public.clients
for each row execute function public.set_updated_at();
drop trigger if exists projects_updated_at on public.projects;
create trigger projects_updated_at before update on public.projects
for each row execute function public.set_updated_at();
drop trigger if exists requirements_updated_at on public.requirements;
create trigger requirements_updated_at before update on public.requirements
for each row execute function public.set_updated_at();
drop trigger if exists change_requests_updated_at on public.change_requests;
create trigger change_requests_updated_at before update on public.change_requests
for each row execute function public.set_updated_at();

-- Enable RLS on all user-facing tables.
alter table public.profiles enable row level security;
alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.clients enable row level security;
alter table public.projects enable row level security;
alter table public.requirements enable row level security;
alter table public.requirement_versions enable row level security;
alter table public.change_requests enable row level security;
alter table public.approvals enable row level security;
alter table public.meeting_notes enable row level security;
alter table public.project_activity enable row level security;

-- Profiles: users can read and update only their own profile.
drop policy if exists profiles_select_self on public.profiles;
create policy profiles_select_self on public.profiles for select using (id = auth.uid());
drop policy if exists profiles_insert_self on public.profiles;
create policy profiles_insert_self on public.profiles for insert with check (id = auth.uid());
drop policy if exists profiles_update_self on public.profiles;
create policy profiles_update_self on public.profiles for update using (id = auth.uid()) with check (id = auth.uid());

-- Workspace access.
drop policy if exists workspaces_select_member on public.workspaces;
create policy workspaces_select_member on public.workspaces for select using (public.is_workspace_member(id));
drop policy if exists workspaces_insert_owner on public.workspaces;
create policy workspaces_insert_owner on public.workspaces for insert with check (created_by = auth.uid());
drop policy if exists workspaces_update_admin on public.workspaces;
create policy workspaces_update_admin on public.workspaces for update using (public.is_workspace_admin(id)) with check (public.is_workspace_admin(id));
drop policy if exists workspaces_delete_owner on public.workspaces;
create policy workspaces_delete_owner on public.workspaces for delete using (exists (select 1 from public.workspace_members wm where wm.workspace_id = id and wm.user_id = auth.uid() and wm.role = 'owner'));

drop policy if exists members_select_self_or_admin on public.workspace_members;
create policy members_select_self_or_admin on public.workspace_members for select using (user_id = auth.uid() or public.is_workspace_admin(workspace_id));
drop policy if exists members_manage_admin on public.workspace_members;
create policy members_manage_admin on public.workspace_members for all using (public.is_workspace_admin(workspace_id)) with check (public.is_workspace_admin(workspace_id));

-- Workspace-scoped data policies.
drop policy if exists clients_member_access on public.clients;
create policy clients_member_access on public.clients for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
drop policy if exists projects_member_access on public.projects;
create policy projects_member_access on public.projects for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
drop policy if exists requirements_member_access on public.requirements;
create policy requirements_member_access on public.requirements for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
drop policy if exists versions_member_access on public.requirement_versions;
create policy versions_member_access on public.requirement_versions for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
drop policy if exists changes_member_access on public.change_requests;
create policy changes_member_access on public.change_requests for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
drop policy if exists approvals_member_access on public.approvals;
create policy approvals_member_access on public.approvals for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));
drop policy if exists meetings_member_access on public.meeting_notes;
create policy meetings_member_access on public.meeting_notes for all using (public.is_workspace_member(workspace_id)) with check (public.is_workspace_member(workspace_id));

-- Activity records: members can read and append events, but cannot edit or delete history.
drop policy if exists activity_member_select on public.project_activity;
create policy activity_member_select on public.project_activity for select using (public.is_workspace_member(workspace_id));
drop policy if exists activity_member_insert on public.project_activity;
create policy activity_member_insert on public.project_activity for insert with check (public.is_workspace_member(workspace_id));

-- Note: do not expose the service_role key in the browser. Use only the publishable/anon
-- key with RLS enabled, or route privileged operations through a server-side function.
