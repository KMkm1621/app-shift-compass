CREATE OR REPLACE FUNCTION public.is_lead() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$ SELECT coalesce(public.has_role(auth.uid(),'schichtleitung'),false) OR coalesce(public.has_role(auth.uid(),'abteilungsleitung'),false) OR coalesce(public.has_role(auth.uid(),'entwicklung'),false) $$;
ALTER POLICY "user_roles lead assign employee" ON public.user_roles WITH CHECK (
 (public.has_role(auth.uid(), 'schichtleitung'::public.app_role) OR public.has_role(auth.uid(), 'abteilungsleitung'::public.app_role))
 AND role IN ('mitarbeiter'::public.app_role, 'schichtleitung'::public.app_role)
 AND user_id <> auth.uid() AND NOT public.has_role(user_id,'entwicklung'::public.app_role));
ALTER POLICY "invites lead create" ON public.invites WITH CHECK (public.is_lead() AND created_by = auth.uid() AND (assigned_role IN ('mitarbeiter'::public.app_role,'schichtleitung'::public.app_role) OR public.has_role(auth.uid(),'entwicklung'::public.app_role)));