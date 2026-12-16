-- Harden RPC grants: management functions must not be callable by anon/public.
-- lookup_invite stays available to anon (invite check before login).

revoke all on function public.claim_developer_access(text, text) from public, anon;
grant execute on function public.claim_developer_access(text, text) to authenticated;

revoke all on function public.create_app_invite(text, text, text, text) from public, anon;
grant execute on function public.create_app_invite(text, text, text, text) to authenticated;

revoke all on function public.delete_app_invite(text) from public, anon;
grant execute on function public.delete_app_invite(text) to authenticated;

revoke all on function public.redeem_invite(text, text, text) from public, anon;
grant execute on function public.redeem_invite(text, text, text) to authenticated;

revoke all on function public.ensure_access_profile(text, text, text, boolean, text) from public, anon;
grant execute on function public.ensure_access_profile(text, text, text, boolean, text) to authenticated;

revoke all on function public.profile_role() from public, anon;
grant execute on function public.profile_role() to authenticated;

revoke all on function public.is_access_manager() from public, anon;
grant execute on function public.is_access_manager() to authenticated;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- Invite lookup only (no passwords, no profile dump) — needed before sign-in.
revoke all on function public.lookup_invite(text) from public;
grant execute on function public.lookup_invite(text) to anon, authenticated;
