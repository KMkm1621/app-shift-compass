CREATE POLICY "user_roles lead read" ON public.user_roles FOR SELECT TO authenticated USING (public.is_lead());
CREATE POLICY "user_roles lead assign employee" ON public.user_roles FOR INSERT TO authenticated WITH CHECK (
  public.has_role(auth.uid(), 'schichtleitung'::public.app_role)
  AND role = 'mitarbeiter'::public.app_role
  AND user_id <> auth.uid()
  AND NOT public.has_role(user_id, 'entwicklung'::public.app_role)
);