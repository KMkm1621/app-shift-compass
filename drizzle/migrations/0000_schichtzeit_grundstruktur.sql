-- ===== Rollen und Rechte =====
create type public.app_role as enum ('mitarbeiter','schichtleitung','entwicklung');
create type public.fault_status as enum ('gemeldet','in_bearbeitung','maschine_erreicht','behoben');

-- ===== Profile =====
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  line int,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.user_roles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  unique (user_id, role)
);

create or replace function public.has_role(_user_id uuid, _role public.app_role)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role = _role)
$$;

create or replace function public.is_lead()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(public.has_role(auth.uid(),'schichtleitung'), false)
      or coalesce(public.has_role(auth.uid(),'entwicklung'), false)
$$;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.profiles TO authenticated;
GRANT ALL ON public.profiles TO service_role;
GRANT SELECT ON public.user_roles TO authenticated;
GRANT ALL ON public.user_roles TO service_role;

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

create policy "profiles own read" on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_lead());
create policy "profiles own update" on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
create policy "profiles lead writes" on public.profiles for all to authenticated
  using (public.is_lead()) with check (public.is_lead());

create policy "user_roles own read" on public.user_roles for select to authenticated
  using (user_id = auth.uid());
create policy "user_roles dev writes" on public.user_roles for all to authenticated
  using (public.has_role(auth.uid(),'entwicklung'))
  with check (public.has_role(auth.uid(),'entwicklung'));

-- ===== Neues Konto: Profil + Rolle =====
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'display_name',''), split_part(coalesce(new.email,''), '@', 1)))
  on conflict (id) do nothing;

  if not exists (select 1 from public.user_roles) then
    insert into public.user_roles (user_id, role) values (new.id, 'entwicklung')
    on conflict (user_id, role) do nothing;
  else
    insert into public.user_roles (user_id, role) values (new.id, 'mitarbeiter')
    on conflict (user_id, role) do nothing;
  end if;
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ===== Zeiterfassung =====
create table public.work_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  starts_at timestamptz not null default now(),
  ends_at timestamptz,
  note text,
  created_at timestamptz not null default now()
);
create index work_entries_user_start on public.work_entries (user_id, starts_at desc);
create unique index work_entries_one_open on public.work_entries (user_id) where ends_at is null;

create table public.work_breaks (
  id uuid primary key default gen_random_uuid(),
  entry_id uuid not null references public.work_entries(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  starts_at timestamptz not null default now(),
  ends_at timestamptz
);
create unique index work_breaks_one_open on public.work_breaks (entry_id) where ends_at is null;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.work_entries TO authenticated;
GRANT ALL ON public.work_entries TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.work_breaks TO authenticated;
GRANT ALL ON public.work_breaks TO service_role;

ALTER TABLE public.work_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.work_breaks ENABLE ROW LEVEL SECURITY;

create policy "work own read" on public.work_entries for select to authenticated
  using (user_id = auth.uid() or public.is_lead());
create policy "work own insert" on public.work_entries for insert to authenticated
  with check (user_id = auth.uid());
create policy "work own update" on public.work_entries for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "work own delete" on public.work_entries for delete to authenticated
  using (user_id = auth.uid());

create policy "breaks own read" on public.work_breaks for select to authenticated
  using (user_id = auth.uid() or public.is_lead());
create policy "breaks own insert" on public.work_breaks for insert to authenticated
  with check (user_id = auth.uid());
create policy "breaks own update" on public.work_breaks for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "breaks own delete" on public.work_breaks for delete to authenticated
  using (user_id = auth.uid());

-- ===== Schichtplan =====
create table public.shift_assignments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  work_date date not null,
  shift_key text not null default 'frei',
  line int,
  unique (user_id, work_date)
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.shift_assignments TO authenticated;
GRANT ALL ON public.shift_assignments TO service_role;
ALTER TABLE public.shift_assignments ENABLE ROW LEVEL SECURITY;

create policy "plan own read" on public.shift_assignments for select to authenticated
  using (user_id = auth.uid() or public.is_lead());
create policy "plan lead writes" on public.shift_assignments for all to authenticated
  using (public.is_lead()) with check (public.is_lead());

-- ===== Maschinen =====
create table public.machines (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  line int not null default 1,
  status text not null default 'läuft',
  unit text not null default 'Stk.',
  stock numeric not null default 0,
  target numeric not null default 100,
  warn_pct numeric not null default 20,
  active boolean not null default true,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.machine_assignments (
  machine_id uuid not null references public.machines(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  primary key (machine_id, user_id)
);

GRANT SELECT, INSERT, UPDATE ON public.machines TO authenticated;
GRANT DELETE ON public.machines TO authenticated;
GRANT ALL ON public.machines TO service_role;
GRANT SELECT, INSERT, DELETE ON public.machine_assignments TO authenticated;
GRANT ALL ON public.machine_assignments TO service_role;

ALTER TABLE public.machines ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.machine_assignments ENABLE ROW LEVEL SECURITY;

create policy "machines read" on public.machines for select to authenticated using (true);
create policy "machines add" on public.machines for insert to authenticated
  with check (created_by = auth.uid());
create policy "machines edit" on public.machines for update to authenticated
  using (true) with check (true);
create policy "machines lead delete" on public.machines for delete to authenticated
  using (public.is_lead());

create policy "assign read" on public.machine_assignments for select to authenticated using (true);
create policy "assign own or lead" on public.machine_assignments for insert to authenticated
  with check (user_id = auth.uid() or public.is_lead());
create policy "assign remove" on public.machine_assignments for delete to authenticated
  using (user_id = auth.uid() or public.is_lead());

-- ===== Störungen =====
create table public.faults (
  id uuid primary key default gen_random_uuid(),
  machine_id uuid references public.machines(id) on delete set null,
  machine_name text not null,
  line int,
  description text not null,
  priority text not null default 'mittel',
  status public.fault_status not null default 'gemeldet',
  reported_by uuid not null references public.profiles(id) on delete cascade,
  reported_at timestamptz not null default now(),
  handled_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now(),
  resolved_at timestamptz
);
create index faults_open_idx on public.faults (status, reported_at desc);

GRANT SELECT, INSERT, UPDATE ON public.faults TO authenticated;
GRANT ALL ON public.faults TO service_role;
ALTER TABLE public.faults ENABLE ROW LEVEL SECURITY;

create policy "faults read" on public.faults for select to authenticated using (true);
create policy "faults report" on public.faults for insert to authenticated
  with check (reported_by = auth.uid());
create policy "faults update" on public.faults for update to authenticated
  using (public.is_lead() or reported_by = auth.uid())
  with check (public.is_lead() or reported_by = auth.uid());

-- ===== Nachrichten und Notizen =====
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null,
  kind text not null default 'notiz',
  created_at timestamptz not null default now()
);

GRANT SELECT, INSERT, UPDATE, DELETE ON public.messages TO authenticated;
GRANT ALL ON public.messages TO service_role;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

create policy "messages read" on public.messages for select to authenticated
  using (kind = 'ansage' or author_id = auth.uid() or public.is_lead());
create policy "messages write" on public.messages for insert to authenticated
  with check (author_id = auth.uid() and (kind <> 'ansage' or public.is_lead()));
create policy "messages delete" on public.messages for delete to authenticated
  using (author_id = auth.uid() or public.is_lead());

-- ===== Wochenberichte =====
create table public.reports (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  week_start date not null,
  payload jsonb not null,
  sent_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, week_start)
);

GRANT SELECT, INSERT, UPDATE ON public.reports TO authenticated;
GRANT ALL ON public.reports TO service_role;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;

create policy "reports own read" on public.reports for select to authenticated
  using (user_id = auth.uid() or public.is_lead());
create policy "reports own write" on public.reports for insert to authenticated
  with check (user_id = auth.uid());
create policy "reports own update" on public.reports for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- ===== Einstellungen (Zuschläge, Zuschlagszeiten, Schichtzeiten) =====
create table public.app_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

GRANT SELECT, INSERT, UPDATE ON public.app_settings TO authenticated;
GRANT ALL ON public.app_settings TO service_role;
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

create policy "settings read" on public.app_settings for select to authenticated using (true);
create policy "settings lead write" on public.app_settings for all to authenticated
  using (public.is_lead()) with check (public.is_lead());

insert into public.app_settings (key, value) values
  ('zuschlaege', '{"nacht_pct":25,"ueberstd_pct":25,"nacht_von":"22:00","nacht_bis":"06:00","tag_soll_stunden":8,"woche_soll_stunden":40,"stunden_lohn":18.50}'::jsonb),
  ('schichtzeiten', '{"frueh":{"label":"Frühschicht","von":"06:00","bis":"14:00"},"spaet":{"label":"Spätschicht","von":"14:00","bis":"22:00"},"nacht":{"label":"Nachtschicht","von":"22:00","bis":"06:00"}}'::jsonb)
on conflict (key) do nothing;

-- ===== Live-Aktualisierung =====
alter publication supabase_realtime add table public.faults;
alter publication supabase_realtime add table public.messages;