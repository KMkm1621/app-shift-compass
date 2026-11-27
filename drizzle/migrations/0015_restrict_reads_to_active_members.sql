CREATE OR REPLACE FUNCTION public.is_active_member()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = auth.uid() AND p.active)
     AND EXISTS (SELECT 1 FROM public.user_roles r WHERE r.user_id = auth.uid())
$$;
REVOKE EXECUTE ON FUNCTION public.is_active_member() FROM anon, public;
GRANT EXECUTE ON FUNCTION public.is_active_member() TO authenticated;

ALTER POLICY "machines read" ON public.machines USING (public.is_active_member());
ALTER POLICY "faults read" ON public.faults USING (public.is_active_member());
ALTER POLICY "assign read" ON public.machine_assignments USING (public.is_active_member());
ALTER POLICY "settings read" ON public.app_settings USING (public.is_active_member());