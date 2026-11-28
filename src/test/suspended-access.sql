-- Run through the migration tool with a privileged test connection.
-- No business records are changed. Checks installed functions and policies.
DO $$
DECLARE
  developer uuid;
  stranger uuid := '00000000-0000-4000-8000-000000000002';
  relation_name text;
  visible_count bigint;
  rejected boolean;
BEGIN
  SELECT p.id INTO developer FROM public.profiles p
  JOIN public.user_roles r ON r.user_id=p.id
  WHERE p.active AND r.role='entwicklung' LIMIT 1;
  IF developer IS NULL THEN RAISE EXCEPTION 'Active developer fixture required'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles WHERE id=stranger) THEN
    RAISE EXCEPTION 'Non-member fixture must not exist';
  END IF;

  IF has_function_privilege('anon','public.has_role(uuid,public.app_role)','EXECUTE') THEN
    RAISE EXCEPTION 'Anonymous role enumeration remains possible';
  END IF;
  IF NOT has_function_privilege('authenticated','public.has_role(uuid,public.app_role)','EXECUTE') THEN
    RAISE EXCEPTION 'Authenticated role management must remain available';
  END IF;

  PERFORM set_config('request.jwt.claim.sub',developer::text,true);
  PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',developer)::text,true);
  IF NOT public.is_lead() OR NOT public.has_role(developer,'entwicklung') THEN
    RAISE EXCEPTION 'Active developer must retain administration';
  END IF;
  rejected := false;
  BEGIN
    UPDATE public.profiles SET active=false WHERE id=developer;
  EXCEPTION WHEN insufficient_privilege THEN rejected := true;
  END;
  IF NOT rejected THEN RAISE EXCEPTION 'Developer account protection must remain intact'; END IF;

  -- Assert a separate restrictive guard for each selected personal read rule.
  FOREACH relation_name IN ARRAY ARRAY['reports','messages','shift_assignments','work_entries'] LOOP
    IF NOT EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname='public' AND tablename=relation_name
      AND permissive='RESTRICTIVE' AND cmd='SELECT'
      AND qual='is_active_member()' AND 'authenticated'=ANY(roles)
    ) THEN RAISE EXCEPTION 'Missing suspension read guard for %',relation_name; END IF;
  END LOOP;

  PERFORM set_config('request.jwt.claim.sub',stranger::text,true);
  PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',stranger)::text,true);
  IF public.is_active_member() OR public.is_lead() OR public.has_role(developer,'entwicklung') THEN
    RAISE EXCEPTION 'Non-members must not gain leadership or inspect other roles';
  END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  FOREACH relation_name IN ARRAY ARRAY['reports','messages','shift_assignments','work_entries','invites'] LOOP
    EXECUTE format('SELECT count(*) FROM public.%I',relation_name) INTO visible_count;
    IF visible_count<>0 THEN RAISE EXCEPTION 'Unauthorized read from %',relation_name; END IF;
  END LOOP;
  WITH changed AS (
    UPDATE public.app_settings SET updated_at=updated_at WHERE key='zuschlaege' RETURNING key
  ) SELECT count(*) INTO visible_count FROM changed;
  IF visible_count<>0 THEN RAISE EXCEPTION 'Unauthorized settings update'; END IF;
  EXECUTE 'RESET ROLE';
  PERFORM set_config('request.jwt.claim.sub','',true);
  PERFORM set_config('request.jwt.claims','{}',true);
END;
$$;