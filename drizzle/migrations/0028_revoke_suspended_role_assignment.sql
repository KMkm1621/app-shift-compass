CREATE POLICY "active role assignment" ON public.user_roles
  AS RESTRICTIVE FOR INSERT TO authenticated
  WITH CHECK (public.is_active_member());