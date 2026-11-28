CREATE OR REPLACE FUNCTION public.is_lead() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
 SELECT public.is_active_member() AND EXISTS (SELECT 1 FROM public.user_roles r WHERE r.user_id=auth.uid() AND r.role IN ('schichtleitung','abteilungsleitung','entwicklung'));
$$;
CREATE OR REPLACE FUNCTION public.has_role(_user_id uuid, _role public.app_role) RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
 SELECT auth.uid() IS NOT NULL
 AND (_user_id=auth.uid() OR public.is_lead())
 AND EXISTS (SELECT 1 FROM public.user_roles r WHERE r.user_id=_user_id AND r.role=_role);
$$;
REVOKE ALL ON FUNCTION public.has_role(uuid, public.app_role) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_role(uuid, public.app_role) TO authenticated, service_role;
-- Protection must inspect stored developer status independently of caller visibility.
CREATE OR REPLACE FUNCTION public.protect_developer_roles() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$ BEGIN
 IF TG_OP='UPDATE' AND NEW.user_id=OLD.user_id AND NEW.role=OLD.role THEN RETURN NEW; END IF;
 IF EXISTS(SELECT 1 FROM public.user_roles WHERE user_id=OLD.user_id AND role='entwicklung') THEN RAISE EXCEPTION 'Einem Entwickler dürfen keine Rollen entzogen oder überschrieben werden.' USING ERRCODE='42501'; END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END; $$;
CREATE OR REPLACE FUNCTION public.protect_developer_profile() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$ BEGIN
 IF EXISTS(SELECT 1 FROM public.user_roles WHERE user_id=OLD.id AND role='entwicklung') THEN
  IF TG_OP='DELETE' THEN RAISE EXCEPTION 'Ein Entwicklerkonto darf nicht gelöscht werden.' USING ERRCODE='42501'; END IF;
  IF NEW.id IS DISTINCT FROM OLD.id OR NEW.active IS DISTINCT FROM OLD.active THEN RAISE EXCEPTION 'Der Verwaltungszugang eines Entwicklers darf nicht eingeschränkt werden.' USING ERRCODE='42501'; END IF;
 END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END; $$;
CREATE POLICY "active report reads" ON public.reports AS RESTRICTIVE FOR SELECT TO authenticated USING(public.is_active_member());
CREATE POLICY "active message reads" ON public.messages AS RESTRICTIVE FOR SELECT TO authenticated USING(public.is_active_member());
CREATE POLICY "active shift reads" ON public.shift_assignments AS RESTRICTIVE FOR SELECT TO authenticated USING(public.is_active_member());
CREATE POLICY "active work reads" ON public.work_entries AS RESTRICTIVE FOR SELECT TO authenticated USING(public.is_active_member());