-- Allow the same signed-in user to re-claim Entwickler when they already own it,
-- or when no universal owner exists yet (recovery after empty profiles).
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
  existing_owner uuid;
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

  select id into existing_owner
  from public.profiles
  where universal = true
  limit 1;

  if existing_owner is not null and existing_owner is distinct from uid then
    return jsonb_build_object(
      'ok', false,
      'error', 'Der Entwickler-Code wurde schon einmal eingelöst — bitte Tab Anmelden nutzen.'
    );
  end if;

  -- Already the owner: refresh profile and return success (re-login / recovery).
  if existing_owner is not null and existing_owner = uid then
    mail := lower(trim(both from coalesce(
      p_email,
      auth.jwt() ->> 'email',
      ''
    )));
    nice_name := nullif(trim(both from coalesce(p_display_name, '')), '');
    update public.profiles
    set
      email = coalesce(nullif(mail, ''), email),
      display_name = coalesce(nice_name, display_name),
      role = 'entwickler',
      active = true,
      invite_token = 'SZ-ENTWICKLER',
      universal = true
    where id = uid;
    insert into public.admins (user_id) values (uid) on conflict do nothing;
    return jsonb_build_object(
      'ok', true,
      'role', 'entwickler',
      'display_name', coalesce(nice_name, 'Entwickler'),
      'universal', true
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

revoke all on function public.claim_developer_access(text, text, text) from public, anon;
grant execute on function public.claim_developer_access(text, text, text) to authenticated;
