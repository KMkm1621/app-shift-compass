CREATE OR REPLACE FUNCTION public.protect_developer_profile()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
 IF public.has_role(OLD.id, 'entwicklung'::public.app_role) THEN
  IF TG_OP = 'DELETE' THEN
   RAISE EXCEPTION 'Ein Entwicklerkonto darf nicht gelöscht werden.' USING ERRCODE = '42501';
  END IF;
  IF NEW.id IS DISTINCT FROM OLD.id OR NEW.active IS DISTINCT FROM OLD.active THEN
   RAISE EXCEPTION 'Der Verwaltungszugang eines Entwicklers darf nicht eingeschränkt werden.' USING ERRCODE = '42501';
  END IF;
 END IF;
 IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
 RETURN NEW;
END; $$;
REVOKE ALL ON FUNCTION public.protect_developer_profile() FROM PUBLIC;
CREATE TRIGGER protect_developer_profile_before_change BEFORE UPDATE OR DELETE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.protect_developer_profile();