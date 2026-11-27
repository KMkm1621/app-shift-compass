CREATE OR REPLACE FUNCTION public.protect_developer_roles() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$ BEGIN
 IF TG_OP = 'UPDATE' AND NEW.user_id = OLD.user_id AND NEW.role = OLD.role THEN RETURN NEW; END IF;
 IF public.has_role(OLD.user_id,'entwicklung'::public.app_role) THEN RAISE EXCEPTION 'Einem Entwickler dürfen keine Rollen entzogen oder überschrieben werden.' USING ERRCODE = '42501'; END IF;
 IF TG_OP = 'DELETE' THEN RETURN OLD; END IF; RETURN NEW;
END; $$;