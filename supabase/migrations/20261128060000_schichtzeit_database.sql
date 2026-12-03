-- SchichtZeit app tables + admin panel access (idempotent)

-- Who is an admin
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = (select auth.uid()));
$$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

-- User directory (browser cannot read auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  display_name text,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;

create or replace function public.handle_auth_user_profile() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, email, created_at)
  values (new.id, new.email, coalesce(new.created_at, now()))
  on conflict (id) do update set email = excluded.email;
  return new;
end $$;
drop trigger if exists on_auth_user_profile on auth.users;
create trigger on_auth_user_profile after insert or update of email on auth.users
  for each row execute function public.handle_auth_user_profile();

drop policy if exists profiles_select_self_or_admin on public.profiles;
create policy profiles_select_self_or_admin on public.profiles for select to authenticated
  using ((select auth.uid()) = id or (select public.is_admin()));
drop policy if exists profiles_update_self_or_admin on public.profiles;
create policy profiles_update_self_or_admin on public.profiles for update to authenticated
  using ((select auth.uid()) = id or (select public.is_admin()))
  with check ((select auth.uid()) = id or (select public.is_admin()));

drop policy if exists admins_select on public.admins;
create policy admins_select on public.admins for select to authenticated
  using ((select auth.uid()) = user_id or (select public.is_admin()));
drop policy if exists admins_insert_admin on public.admins;
create policy admins_insert_admin on public.admins for insert to authenticated
  with check ((select public.is_admin()));
drop policy if exists admins_delete_admin on public.admins;
create policy admins_delete_admin on public.admins for delete to authenticated
  using ((select public.is_admin()) and user_id <> (select auth.uid()));

-- Stempelzeiten
create table if not exists public.time_stamps (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users (id) on delete set null,
  stamped_at timestamptz not null default now(),
  label text not null,
  kind text not null check (kind in ('kommen', 'gehen', 'pause_start', 'pause_ende')),
  note text,
  created_at timestamptz not null default now()
);
alter table public.time_stamps enable row level security;

-- Maschinen
create table if not exists public.machines (
  id uuid primary key default gen_random_uuid(),
  code text unique,
  name text not null,
  hall text,
  status text not null default 'Läuft' check (status in ('Läuft', 'Wartung', 'Störung')),
  operator_name text,
  photo_url text,
  uptime numeric not null default 0 check (uptime >= 0 and uptime <= 1),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.machines enable row level security;

-- Produktionslinien
create table if not exists public.production_lines (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  shift text not null default 'Früh' check (shift in ('Früh', 'Spät', 'Nacht')),
  jobs integer not null default 0 check (jobs >= 0),
  photo_url text,
  accent text,
  created_at timestamptz not null default now()
);
alter table public.production_lines enable row level security;

-- Schichtplan
create table if not exists public.shift_slots (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users (id) on delete set null,
  day_label text not null,
  shift_label text not null,
  time_range text,
  mine boolean not null default false,
  starts_on date,
  created_at timestamptz not null default now()
);
alter table public.shift_slots enable row level security;

-- Berichte
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  meta text,
  status text not null default 'Offen' check (status in ('Offen', 'Eingereicht', 'Geprüft')),
  created_at timestamptz not null default now()
);
alter table public.reports enable row level security;

-- Nachrichten
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  sender text not null,
  preview text not null,
  unread boolean not null default true,
  user_id uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.messages enable row level security;

-- Störungen
create table if not exists public.faults (
  id uuid primary key default gen_random_uuid(),
  code text,
  machine_name text not null,
  title text not null,
  priority text not null default 'Mittel' check (priority in ('Niedrig', 'Mittel', 'Hoch')),
  status text not null default 'offen' check (status in ('offen', 'in_arbeit', 'geschlossen')),
  photo_url text,
  description text,
  opened_at timestamptz not null default now(),
  created_by uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);
alter table public.faults enable row level security;

-- Owner policies (authenticated) + admin CRUD on every app table
drop policy if exists time_stamps_select_own on public.time_stamps;
create policy time_stamps_select_own on public.time_stamps for select to authenticated
  using ((select auth.uid()) = user_id or (select public.is_admin()));
drop policy if exists time_stamps_insert_own on public.time_stamps;
create policy time_stamps_insert_own on public.time_stamps for insert to authenticated
  with check ((select auth.uid()) = user_id or (select public.is_admin()));
drop policy if exists time_stamps_update_own on public.time_stamps;
create policy time_stamps_update_own on public.time_stamps for update to authenticated
  using ((select auth.uid()) = user_id or (select public.is_admin()))
  with check ((select auth.uid()) = user_id or (select public.is_admin()));
drop policy if exists time_stamps_delete_own on public.time_stamps;
create policy time_stamps_delete_own on public.time_stamps for delete to authenticated
  using ((select auth.uid()) = user_id or (select public.is_admin()));

drop policy if exists machines_select_auth on public.machines;
create policy machines_select_auth on public.machines for select to authenticated using (true);
drop policy if exists machines_insert_admin on public.machines;
create policy machines_insert_admin on public.machines for insert to authenticated
  with check ((select public.is_admin()));
drop policy if exists machines_update_admin on public.machines;
create policy machines_update_admin on public.machines for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists machines_delete_admin on public.machines;
create policy machines_delete_admin on public.machines for delete to authenticated
  using ((select public.is_admin()));

drop policy if exists production_lines_select_auth on public.production_lines;
create policy production_lines_select_auth on public.production_lines for select to authenticated using (true);
drop policy if exists production_lines_insert_admin on public.production_lines;
create policy production_lines_insert_admin on public.production_lines for insert to authenticated
  with check ((select public.is_admin()));
drop policy if exists production_lines_update_admin on public.production_lines;
create policy production_lines_update_admin on public.production_lines for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists production_lines_delete_admin on public.production_lines;
create policy production_lines_delete_admin on public.production_lines for delete to authenticated
  using ((select public.is_admin()));

drop policy if exists shift_slots_select_auth on public.shift_slots;
create policy shift_slots_select_auth on public.shift_slots for select to authenticated
  using (true);
drop policy if exists shift_slots_insert_admin on public.shift_slots;
create policy shift_slots_insert_admin on public.shift_slots for insert to authenticated
  with check ((select public.is_admin()));
drop policy if exists shift_slots_update_admin on public.shift_slots;
create policy shift_slots_update_admin on public.shift_slots for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists shift_slots_delete_admin on public.shift_slots;
create policy shift_slots_delete_admin on public.shift_slots for delete to authenticated
  using ((select public.is_admin()));

drop policy if exists reports_select_auth on public.reports;
create policy reports_select_auth on public.reports for select to authenticated using (true);
drop policy if exists reports_insert_admin on public.reports;
create policy reports_insert_admin on public.reports for insert to authenticated
  with check ((select public.is_admin()));
drop policy if exists reports_update_admin on public.reports;
create policy reports_update_admin on public.reports for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists reports_delete_admin on public.reports;
create policy reports_delete_admin on public.reports for delete to authenticated
  using ((select public.is_admin()));

drop policy if exists messages_select_own on public.messages;
create policy messages_select_own on public.messages for select to authenticated
  using (user_id is null or (select auth.uid()) = user_id or (select public.is_admin()));
drop policy if exists messages_insert_admin on public.messages;
create policy messages_insert_admin on public.messages for insert to authenticated
  with check ((select public.is_admin()));
drop policy if exists messages_update_admin on public.messages;
create policy messages_update_admin on public.messages for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists messages_delete_admin on public.messages;
create policy messages_delete_admin on public.messages for delete to authenticated
  using ((select public.is_admin()));

drop policy if exists faults_select_auth on public.faults;
create policy faults_select_auth on public.faults for select to authenticated using (true);
drop policy if exists faults_insert_auth on public.faults;
create policy faults_insert_auth on public.faults for insert to authenticated
  with check (created_by = (select auth.uid()) or (select public.is_admin()));
drop policy if exists faults_update_admin on public.faults;
create policy faults_update_admin on public.faults for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));
drop policy if exists faults_delete_admin on public.faults;
create policy faults_delete_admin on public.faults for delete to authenticated
  using ((select public.is_admin()));

-- Photo storage for machines / faults
insert into storage.buckets (id, name, public) values ('schicht-images', 'schicht-images', true)
  on conflict (id) do nothing;
drop policy if exists schicht_images_public_read on storage.objects;
create policy schicht_images_public_read on storage.objects for select to public
  using (bucket_id = 'schicht-images');
drop policy if exists schicht_images_admin_insert on storage.objects;
create policy schicht_images_admin_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'schicht-images' and (select public.is_admin()));
drop policy if exists schicht_images_admin_update on storage.objects;
create policy schicht_images_admin_update on storage.objects for update to authenticated
  using (bucket_id = 'schicht-images' and (select public.is_admin()));
drop policy if exists schicht_images_admin_delete on storage.objects;
create policy schicht_images_admin_delete on storage.objects for delete to authenticated
  using (bucket_id = 'schicht-images' and (select public.is_admin()));
