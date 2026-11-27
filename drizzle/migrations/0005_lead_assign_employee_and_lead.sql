ALTER POLICY "user_roles lead assign employee" ON public.user_roles WITH CHECK (
  public.has_role(auth.uid(), 'schichtleitung'::public.app_role)
  AND role IN ('mitarbeiter'::public.app_role, 'schichtleitung'::public.app_role)
  AND user_id <> auth.uid()
  AND NOT public.has_role(user_id, 'entwicklung'::public.app_role)
);