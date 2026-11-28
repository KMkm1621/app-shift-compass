DROP POLICY IF EXISTS "invites lead create" ON public.invites;
CREATE POLICY "invites lead create" ON public.invites FOR INSERT TO authenticated
WITH CHECK (public.is_lead() AND created_by = auth.uid() AND (assigned_role = 'mitarbeiter'::public.app_role OR (public.has_role(auth.uid(),'entwicklung'::public.app_role) AND public.is_active_member())));