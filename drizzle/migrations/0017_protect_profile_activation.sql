CREATE OR REPLACE FUNCTION public.guard_profile_activation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NEW.active IS DISTINCT FROM OLD.active
     AND NOT (coalesce(public.has_role(auth.uid(), 'entwicklung'::public.app_role), false)
              AND coalesce(public.is_active_member(), false)) THEN
    RAISE EXCEPTION 'Nur aktive Entwicklung darf Konten sperren oder freischalten.' USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.guard_profile_activation() FROM PUBLIC;
CREATE TRIGGER guard_profile_activation_before_update
BEFORE UPDATE ON public.profiles
FOR EACH ROW EXECUTE FUNCTION public.guard_profile_activation();