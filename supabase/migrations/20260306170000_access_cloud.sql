-- Shared Mitarbeiterzugang across devices (invite + email/password via Auth).
-- Never select from auth.users — use auth.uid() / auth.jwt() and client-passed email.

alter table public.profiles
  add column if not exists role text not null default 'mitarbeiter'
    check (role in ('entwickler', 'leitung', 'schichtfuehrer', 'mitarbeiter')),
  add column if not exists active boolean not null default true,
  add column if not exists invite_token text,
  add column if not exists universal boolean not null default false;

alter table public.invitations
  drop constraint if exists invitations_role_check;

alter table public.invitations
  add constraint invitations_role_check
  check (role in ('entwickler', 'leitung', 'schichtfuehrer', 'mitarbeiter'));

alter table public.invitations
  add column if not exists person_name text;

create or replace function public.profile_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.profiles where id = auth.uid();
$$;
revoke all on function public.profile_role() from public;
grant execute on function public.profile_role() to authenticated;

create or replace function public.is_access_manager() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid()
      and active = true
      and role in ('entwickler', 'leitung')
  );
$$;
revoke all on function public.is_access_manager() from public;
grant execute on function public.is_access_manager() to authenticated;

drop policy if exists profiles_select_self_or_admin on public.profiles;
create policy profiles_select_self_or_admin on public.profiles
  for select to authenticated
  using (
    (select auth.uid()) = id
    or (select public.is_admin())
    or (select public.is_access_manager())
  );

drop policy if exists profiles_update_self_or_admin on public.profiles;
create policy profiles_update_self_or_admin on public.profiles
  for update to authenticated
  using (
    (select auth.uid()) = id
    or (select public.is_admin())
    or (select public.is_access_manager())
  )
  with check (
    (select auth.uid()) = id
    or (select public.is_admin())
    or (select public.is_access_manager())
  );

drop policy if exists profiles_insert_self on public.profiles;
create policy profiles_insert_self on public.profiles
  for insert to authenticated
  with check ((select auth.uid()) = id);

drop policy if exists invitations_select_admin on public.invitations;
create policy invitations_select_admin on public.invitations
  for select to authenticated
  using (
    (select public.is_admin())
    or (select public.is_access_manager())
    or created_by = auth.uid()
  );

drop policy if exists invitations_insert_admin on public.invitations;
create policy invitations_insert_admin on public.invitations
  for insert to authenticated
  with check (
    (select public.is_admin())
    or (select public.is_access_manager())
  );

drop policy if exists invitations_update_admin on public.invitations;
create policy invitations_update_admin on public.invitations
  for update to authenticated
  using (
    (select public.is_admin())
    or (select public.is_access_manager())
    or created_by = auth.uid()
  )
  with check (
    (select public.is_admin())
    or (select public.is_access_manager())
    or created_by = auth.uid()
  );

drop policy if exists invitations_delete_admin on public.invitations;
create policy invitations_delete_admin on public.invitations
  for delete to authenticated
  using (
    (select public.is_admin())
    or (select public.is_access_manager())
  );

create or replace function public.lookup_invite(p_token text)
returns table (
  token text,
  role text,
  person_name text,
  email_hint text
)
language plpgsql
security definer
set search_path = public
as $$
declare
  cleaned text := upper(trim(both from coalesce(p_token, '')));
begin
  if cleaned = '' then
    return;
  end if;
  return query
  select i.token, i.role, i.person_name, i.email_hint
  from public.invitations i
  where upper(i.token) = cleaned
    and i.used_at is null
    and (i.expires_at is null or i.expires_at > now())
  limit 1;
end;
$$;
revoke all on function public.lookup_invite(text) from public;
grant execute on function public.lookup_invite(text) to anon, authenticated;

create or replace function public.redeem_invite(
  p_token text,
  p_display_name text default null,
  p_email text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  cleaned text := upper(trim(both from coalesce(p_token, '')));
  inv public.invitations%rowtype;
  uid uuid := auth.uid();
  nice_name text;
  mail text;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Bitte zuerst Konto anlegen.');
  end if;
  if cleaned = '' then
    return jsonb_build_object('ok', false, 'error', 'Einladungscode fehlt.');
  end if;

  select * into inv
  from public.invitations i
  where upper(i.token) = cleaned
    and i.used_at is null
    and (i.expires_at is null or i.expires_at > now())
  for update;

  if not found then
    return jsonb_build_object(
      'ok', false,
      'error', 'Einladung ungültig oder schon benutzt.'
    );
  end if;

  mail := lower(trim(both from coalesce(
    p_email,
    auth.jwt() ->> 'email',
    ''
  )));
  nice_name := nullif(trim(both from coalesce(p_display_name, '')), '');
  if nice_name is null then
    nice_name := nullif(trim(both from coalesce(inv.person_name, '')), '');
  end if;
  if nice_name is null then
    nice_name := split_part(coalesce(nullif(mail, ''), 'Mitarbeiter'), '@', 1);
  end if;

  insert into public.profiles (id, email, display_name, role, active, invite_token, universal)
  values (
    uid,
    nullif(mail, ''),
    nice_name,
    inv.role,
    true,
    inv.token,
    false
  )
  on conflict (id) do update set
    email = coalesce(excluded.email, public.profiles.email),
    display_name = excluded.display_name,
    role = excluded.role,
    active = true,
    invite_token = excluded.invite_token,
    universal = false;

  update public.invitations
  set used_at = now()
  where id = inv.id;

  return jsonb_build_object(
    'ok', true,
    'role', inv.role,
    'display_name', nice_name,
    'token', inv.token
  );
end;
$$;
revoke all on function public.redeem_invite(text, text, text) from public;
grant execute on function public.redeem_invite(text, text, text) to authenticated;

create or replace function public.claim_developer_access(
  p_display_name text default null,
  p_email text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  uid uuid := auth.uid();
  nice_name text;
  mail text;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Bitte zuerst Konto anlegen.');
  end if;

  if exists (select 1 from public.profiles where universal = true) then
    return jsonb_build_object(
      'ok', false,
      'error', 'Der Entwickler-Code wurde schon einmal eingelöst — bitte Tab Anmelden nutzen.'
    );
  end if;

  mail := lower(trim(both from coalesce(
    p_email,
    auth.jwt() ->> 'email',
    ''
  )));
  nice_name := nullif(trim(both from coalesce(p_display_name, '')), '');
  if nice_name is null then
    nice_name := 'Entwickler';
  end if;

  insert into public.profiles (id, email, display_name, role, active, invite_token, universal)
  values (
    uid,
    nullif(mail, ''),
    nice_name,
    'entwickler',
    true,
    'SZ-ENTWICKLER',
    true
  )
  on conflict (id) do update set
    email = coalesce(excluded.email, public.profiles.email),
    display_name = excluded.display_name,
    role = 'entwickler',
    active = true,
    invite_token = 'SZ-ENTWICKLER',
    universal = true;

  insert into public.admins (user_id)
  values (uid)
  on conflict (user_id) do nothing;

  return jsonb_build_object(
    'ok', true,
    'role', 'entwickler',
    'display_name', nice_name,
    'universal', true
  );
end;
$$;
revoke all on function public.claim_developer_access(text, text) from public;
grant execute on function public.claim_developer_access(text, text) to authenticated;

create or replace function public.create_app_invite(
  p_role text,
  p_person_name text default null,
  p_token text default null,
  p_email_hint text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  uid uuid := auth.uid();
  my_role text;
  cleaned_role text := lower(trim(both from coalesce(p_role, '')));
  token text := upper(trim(both from coalesce(p_token, '')));
  person text := nullif(trim(both from coalesce(p_person_name, '')), '');
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Bitte zuerst anmelden.');
  end if;

  select role into my_role from public.profiles where id = uid and active = true;
  if my_role is null or my_role not in ('entwickler', 'leitung') then
    return jsonb_build_object(
      'ok', false,
      'error', 'Nur Leitung oder Entwickler können Zugänge erzeugen.'
    );
  end if;
  if my_role = 'leitung' and cleaned_role = 'entwickler' then
    return jsonb_build_object(
      'ok', false,
      'error', 'Leitung darf keinen Entwickler-Zugang erzeugen.'
    );
  end if;
  if cleaned_role not in ('entwickler', 'leitung', 'schichtfuehrer', 'mitarbeiter') then
    return jsonb_build_object('ok', false, 'error', 'Unbekannte Rolle.');
  end if;
  if token = '' then
    return jsonb_build_object('ok', false, 'error', 'Einladungscode fehlt.');
  end if;
  if person is null then
    person := initcap(cleaned_role) || '-Zugang';
  end if;

  insert into public.invitations (token, role, email_hint, person_name, created_by)
  values (
    token,
    cleaned_role,
    nullif(trim(both from coalesce(p_email_hint, '')), ''),
    person,
    uid
  );

  return jsonb_build_object(
    'ok', true,
    'token', token,
    'role', cleaned_role,
    'person_name', person
  );
exception
  when unique_violation then
    return jsonb_build_object(
      'ok', false,
      'error', 'Dieser Code existiert schon — bitte erneut erzeugen.'
    );
end;
$$;
revoke all on function public.create_app_invite(text, text, text, text) from public;
grant execute on function public.create_app_invite(text, text, text, text) to authenticated;

create or replace function public.delete_app_invite(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  cleaned text := upper(trim(both from coalesce(p_token, '')));
  removed int;
begin
  if auth.uid() is null or not public.is_access_manager() then
    return jsonb_build_object('ok', false, 'error', 'Keine Berechtigung.');
  end if;
  delete from public.invitations where upper(token) = cleaned;
  get diagnostics removed = row_count;
  if removed = 0 then
    return jsonb_build_object('ok', false, 'error', 'Einladung nicht gefunden.');
  end if;
  return jsonb_build_object('ok', true);
end;
$$;
revoke all on function public.delete_app_invite(text) from public;
grant execute on function public.delete_app_invite(text) to authenticated;

create or replace function public.ensure_access_profile(
  p_display_name text,
  p_role text,
  p_invite_token text default null,
  p_universal boolean default false,
  p_email text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  uid uuid := auth.uid();
  cleaned_role text := lower(trim(both from coalesce(p_role, 'mitarbeiter')));
  nice_name text := nullif(trim(both from coalesce(p_display_name, '')), '');
  mail text;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Nicht angemeldet.');
  end if;
  if cleaned_role not in ('entwickler', 'leitung', 'schichtfuehrer', 'mitarbeiter') then
    cleaned_role := 'mitarbeiter';
  end if;
  mail := lower(trim(both from coalesce(
    p_email,
    auth.jwt() ->> 'email',
    ''
  )));
  if nice_name is null then
    nice_name := split_part(coalesce(nullif(mail, ''), 'Nutzer'), '@', 1);
  end if;

  insert into public.profiles (id, email, display_name, role, active, invite_token, universal)
  values (
    uid,
    nullif(mail, ''),
    nice_name,
    cleaned_role,
    true,
    nullif(trim(both from coalesce(p_invite_token, '')), ''),
    coalesce(p_universal, false) and cleaned_role = 'entwickler'
  )
  on conflict (id) do update set
    email = coalesce(excluded.email, public.profiles.email),
    display_name = coalesce(nullif(public.profiles.display_name, ''), excluded.display_name),
    role = case
      when public.profiles.universal then public.profiles.role
      when public.profiles.role is not null then public.profiles.role
      else excluded.role
    end,
    invite_token = coalesce(public.profiles.invite_token, excluded.invite_token),
    universal = public.profiles.universal or excluded.universal;

  if (select universal from public.profiles where id = uid) then
    insert into public.admins (user_id) values (uid) on conflict do nothing;
  end if;

  return jsonb_build_object('ok', true);
end;
$$;
revoke all on function public.ensure_access_profile(text, text, text, boolean, text) from public;
grant execute on function public.ensure_access_profile(text, text, text, boolean, text) to authenticated;
