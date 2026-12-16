-- Stop invite scraping: unused invitations must not be listable by anon/anyone.
drop policy if exists invitations_select_by_token on public.invitations;

-- Profiles: no self-insert as Entwickler/Leitung; role changes only via DEFINER RPCs.
drop policy if exists profiles_insert_self on public.profiles;
create policy profiles_insert_self on public.profiles
  for insert to authenticated
  with check (
    (select auth.uid()) = id
    and role = 'mitarbeiter'
    and coalesce(universal, false) = false
  );

drop policy if exists profiles_update_self_or_admin on public.profiles;

-- Self: may change name/email only — never role, active, universal, invite_token.
create policy profiles_update_self on public.profiles
  for update to authenticated
  using ((select auth.uid()) = id)
  with check (
    (select auth.uid()) = id
    and role = (select p.role from public.profiles p where p.id = (select auth.uid()))
    and coalesce(universal, false) = (
      select coalesce(p.universal, false)
      from public.profiles p
      where p.id = (select auth.uid())
    )
    and active = (select p.active from public.profiles p where p.id = (select auth.uid()))
    and invite_token is not distinct from (
      select p.invite_token from public.profiles p where p.id = (select auth.uid())
    )
  );

-- Managers/admins: full profile updates (activate, rename others).
create policy profiles_update_manager on public.profiles
  for update to authenticated
  using (
    (select public.is_admin())
    or (select public.is_access_manager())
  )
  with check (
    (select public.is_admin())
    or (select public.is_access_manager())
  );

-- ensure_access_profile must never escalate role/universal (redeem/claim do that).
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
  nice_name text := nullif(trim(both from coalesce(p_display_name, '')), '');
  mail text;
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Nicht angemeldet.');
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
    'mitarbeiter',
    true,
    null,
    false
  )
  on conflict (id) do update set
    email = coalesce(excluded.email, public.profiles.email),
    display_name = coalesce(
      nullif(public.profiles.display_name, ''),
      excluded.display_name
    );
  -- Intentionally ignore p_role / p_universal / p_invite_token to block escalation.

  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.ensure_access_profile(text, text, text, boolean, text) from public, anon;
grant execute on function public.ensure_access_profile(text, text, text, boolean, text) to authenticated;

-- claim_developer_access requires the secret invite code (not just a signed-in session).
create or replace function public.claim_developer_access(
  p_display_name text default null,
  p_email text default null,
  p_token text default null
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
  cleaned text := upper(trim(both from coalesce(p_token, '')));
begin
  if uid is null then
    return jsonb_build_object('ok', false, 'error', 'Bitte zuerst Konto anlegen.');
  end if;

  if cleaned is distinct from 'SZ-ENTWICKLER' then
    return jsonb_build_object(
      'ok', false,
      'error', 'Entwickler-Code fehlt oder ist ungültig.'
    );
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

-- Drop old 2-arg overload if present, keep 3-arg with optional token.
drop function if exists public.claim_developer_access(text, text);

revoke all on function public.claim_developer_access(text, text, text) from public, anon;
grant execute on function public.claim_developer_access(text, text, text) to authenticated;
