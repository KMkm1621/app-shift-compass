-- Invite-only access: developers create tickets; others redeem via link/code.
create table if not exists public.invitations (
  id uuid primary key default gen_random_uuid(),
  token text not null unique,
  role text not null check (role in ('entwickler', 'leitung', 'mitarbeiter')),
  email_hint text,
  created_by uuid references auth.users (id) on delete set null,
  used_at timestamptz,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.invitations enable row level security;

drop policy if exists invitations_select_admin on public.invitations;
create policy invitations_select_admin on public.invitations
  for select to authenticated
  using ((select public.is_admin()) or created_by = auth.uid());

drop policy if exists invitations_insert_admin on public.invitations;
create policy invitations_insert_admin on public.invitations
  for insert to authenticated
  with check ((select public.is_admin()) or created_by = auth.uid());

drop policy if exists invitations_update_admin on public.invitations;
create policy invitations_update_admin on public.invitations
  for update to authenticated
  using ((select public.is_admin()) or created_by = auth.uid())
  with check ((select public.is_admin()) or created_by = auth.uid());

drop policy if exists invitations_delete_admin on public.invitations;
create policy invitations_delete_admin on public.invitations
  for delete to authenticated
  using ((select public.is_admin()));

-- Redeemer may look up a single unused token (invite redeem before full session).
drop policy if exists invitations_select_by_token on public.invitations;
create policy invitations_select_by_token on public.invitations
  for select to anon, authenticated
  using (used_at is null and (expires_at is null or expires_at > now()));
