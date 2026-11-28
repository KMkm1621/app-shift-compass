CREATE POLICY "active fault updates" ON public.faults
AS RESTRICTIVE FOR UPDATE TO authenticated
USING (public.is_active_member())
WITH CHECK (public.is_active_member());
COMMENT ON POLICY "active fault updates" ON public.faults IS 'Suspended accounts cannot update fault records; existing ownership, leadership and area rules still apply.';