-- Regression test: suspended accounts must not grant roles.
-- Execute through the database migration tool on a privileged connection.
-- Temporary rows only; never suspend or alter a real account.
DO $$
DECLARE
  developer uuid;
  nonmember uuid := '00000000-0000-4000-8000-000000000005';
  guard_check text;
  denied boolean;
BEGIN
  SELECT p.id INTO developer FROM public.profiles p
  JOIN public.user_roles r ON r.user_id=p.id
  WHERE p.active AND r.role='entwicklung' LIMIT 1;
  IF developer IS NULL THEN RAISE EXCEPTION 'Active developer fixture required'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles WHERE id=nonmember) THEN
    RAISE EXCEPTION 'Non-member fixture must not exist';
  END IF;

  SELECT with_check INTO guard_check FROM pg_policies
  WHERE schemaname='public' AND tablename='user_roles'
    AND policyname='active role assignment' AND permissive='RESTRICTIVE'
    AND cmd='INSERT' AND roles=ARRAY['authenticated']::name[];
  IF guard_check IS DISTINCT FROM 'is_active_member()' THEN
    RAISE EXCEPTION 'Role INSERT must require active membership';
  END IF;
  IF (SELECT count(*) FROM pg_policies WHERE schemaname='public' AND tablename='user_roles'
    AND policyname IN ('user_roles lead assign employee','user_roles dev writes','area role assignment'))<>3 THEN
    RAISE EXCEPTION 'Existing role assignment rules must remain';
  END IF;

  CREATE TEMP TABLE schichtzeit_role_guard_test (
    granted_by uuid NOT NULL, target integer NOT NULL
  ) ON COMMIT DROP;
  GRANT SELECT, INSERT ON schichtzeit_role_guard_test TO authenticated;
  ALTER TABLE schichtzeit_role_guard_test ENABLE ROW LEVEL SECURITY;
  CREATE POLICY test_read ON schichtzeit_role_guard_test FOR SELECT TO authenticated USING (true);
  -- Stands in for a retained lead role: the permissive rule alone lets the caller grant.
  CREATE POLICY test_grant ON schichtzeit_role_guard_test FOR INSERT TO authenticated
    WITH CHECK (granted_by=auth.uid());
  -- Use the actual installed production guard, not a duplicate approximation.
  EXECUTE format('CREATE POLICY test_active_grant ON schichtzeit_role_guard_test
    AS RESTRICTIVE FOR INSERT TO authenticated WITH CHECK (%s)', guard_check);

  PERFORM set_config('request.jwt.claim.sub', developer::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub',developer)::text, true);
  IF NOT public.is_active_member() THEN RAISE EXCEPTION 'Active developer must remain active'; END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  INSERT INTO schichtzeit_role_guard_test VALUES (developer, 1);
  EXECUTE 'RESET ROLE';

  PERFORM set_config('request.jwt.claim.sub', nonmember::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub',nonmember)::text, true);
  IF public.is_active_member() THEN RAISE EXCEPTION 'Non-member must be inactive'; END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  denied := false;
  BEGIN
    INSERT INTO schichtzeit_role_guard_test VALUES (nonmember, 2);
  EXCEPTION WHEN insufficient_privilege THEN denied := true;
  END;
  IF NOT denied THEN RAISE EXCEPTION 'Inactive identity must not grant a role'; END IF;
  -- The real table must refuse the same identity as well.
  denied := false;
  BEGIN
    INSERT INTO public.user_roles (user_id, role) VALUES (developer, 'schichtleitung');
  EXCEPTION WHEN insufficient_privilege THEN denied := true;
  END;
  IF NOT denied THEN RAISE EXCEPTION 'Inactive identity must not grant a real role'; END IF;
  EXECUTE 'RESET ROLE';

  IF (SELECT count(*) FROM schichtzeit_role_guard_test)<>1 THEN
    RAISE EXCEPTION 'Only the active grant may persist';
  END IF;
  PERFORM set_config('request.jwt.claim.sub','',true);
  PERFORM set_config('request.jwt.claims','{}',true);
END;
$$;