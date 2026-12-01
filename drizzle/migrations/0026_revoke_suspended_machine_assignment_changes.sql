CREATE POLICY "active assignment inserts" ON public.machine_assignments
  AS RESTRICTIVE FOR INSERT TO authenticated
  WITH CHECK (public.is_active_member());

CREATE POLICY "active assignment deletes" ON public.machine_assignments
  AS RESTRICTIVE FOR DELETE TO authenticated
  USING (public.is_active_member());