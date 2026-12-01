-- Regression test for suspended accounts changing machine assignments.
-- Execute through the database migration tool on a privileged connection.
-- Temporary rows only; never suspend or alter a real account.
-- A non-member identity exercises the same false membership guard.
DO $$
DECLARE
  developer uuid;
  nonmember uuid := '00000000-0000-4000-8000-000000000004';
  guard_insert text;
  guard_delete text;
  changed integer;
  denied boolean;
BEGIN
  SELECT p.id INTO developer FROM public.profiles p
  JOIN public.user_roles r ON r.user_id=p.id
  WHERE p.active AND r.role='entwicklung' LIMIT 1;
  IF developer IS NULL THEN RAISE EXCEPTION 'Active developer fixture required'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles WHERE id=nonmember) THEN
    RAISE EXCEPTION 'Non-member fixture must not exist';
  END IF;

  SELECT with_check INTO guard_insert FROM pg_policies
  WHERE schemaname='public' AND tablename='machine_assignments'
    AND policyname='active assignment inserts' AND permissive='RESTRICTIVE'
    AND cmd='INSERT' AND roles=ARRAY['authenticated']::name[];
  SELECT qual INTO guard_delete FROM pg_policies
  WHERE schemaname='public' AND tablename='machine_assignments'
    AND policyname='active assignment deletes' AND permissive='RESTRICTIVE'
    AND cmd='DELETE' AND roles=ARRAY['authenticated']::name[];
  IF guard_insert IS DISTINCT FROM 'is_active_member()'
    OR guard_delete IS DISTINCT FROM 'is_active_member()' THEN
    RAISE EXCEPTION 'Assignment INSERT and DELETE must require active membership';
  END IF;
  IF (SELECT count(*) FROM pg_policies WHERE schemaname='public'
    AND tablename='machine_assignments' AND permissive='PERMISSIVE'
    AND ((policyname='assign own or lead' AND with_check='((user_id = auth.uid()) OR is_lead())')
      OR (policyname='assign remove' AND qual='((user_id = auth.uid()) OR is_lead())')))<>2 THEN
    RAISE EXCEPTION 'Existing ownership and leadership rules must remain unchanged';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
    AND tablename='machine_assignments' AND permissive='PERMISSIVE' AND cmd IN ('UPDATE','ALL')) THEN
    RAISE EXCEPTION 'Assignment UPDATE must stay denied';
  END IF;

  CREATE TEMP TABLE schichtzeit_assignment_guard_test (
    machine integer NOT NULL, user_id uuid NOT NULL
  ) ON COMMIT DROP;
  INSERT INTO schichtzeit_assignment_guard_test VALUES (1, developer), (1, nonmember);
  GRANT SELECT, INSERT, DELETE ON schichtzeit_assignment_guard_test TO authenticated;
  ALTER TABLE schichtzeit_assignment_guard_test ENABLE ROW LEVEL SECURITY;
  CREATE POLICY test_read ON schichtzeit_assignment_guard_test FOR SELECT TO authenticated USING (true);
  CREATE POLICY test_own_insert ON schichtzeit_assignment_guard_test FOR INSERT TO authenticated
    WITH CHECK (user_id=auth.uid());
  CREATE POLICY test_own_delete ON schichtzeit_assignment_guard_test FOR DELETE TO authenticated
    USING (user_id=auth.uid());
  -- Use the actual installed production guards, not duplicate approximations.
  EXECUTE format('CREATE POLICY test_active_insert ON schichtzeit_assignment_guard_test
    AS RESTRICTIVE FOR INSERT TO authenticated WITH CHECK (%s)', guard_insert);
  EXECUTE format('CREATE POLICY test_active_delete ON schichtzeit_assignment_guard_test
    AS RESTRICTIVE FOR DELETE TO authenticated USING (%s)', guard_delete);

  PERFORM set_config('request.jwt.claim.sub', developer::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub',developer)::text, true);
  IF NOT public.is_active_member() THEN RAISE EXCEPTION 'Active developer must remain active'; END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  INSERT INTO schichtzeit_assignment_guard_test VALUES (2, developer);
  DELETE FROM schichtzeit_assignment_guard_test WHERE machine=1 AND user_id=developer;
  GET DIAGNOSTICS changed=ROW_COUNT;
  IF changed<>1 THEN RAISE EXCEPTION 'Active member must still remove own assignment'; END IF;
  EXECUTE 'RESET ROLE';

  PERFORM set_config('request.jwt.claim.sub', nonmember::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub',nonmember)::text, true);
  IF public.is_active_member() THEN RAISE EXCEPTION 'Non-member must be inactive'; END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  denied := false;
  BEGIN
    INSERT INTO schichtzeit_assignment_guard_test VALUES (2, nonmember);
  EXCEPTION WHEN insufficient_privilege THEN denied := true;
  END;
  IF NOT denied THEN RAISE EXCEPTION 'Inactive identity must not add itself to a machine'; END IF;
  DELETE FROM schichtzeit_assignment_guard_test WHERE user_id=nonmember;
  GET DIAGNOSTICS changed=ROW_COUNT;
  IF changed<>0 THEN RAISE EXCEPTION 'Inactive identity must not remove its assignment'; END IF;
  EXECUTE 'RESET ROLE';

  IF (SELECT count(*) FROM schichtzeit_assignment_guard_test WHERE user_id=nonmember)<>1 THEN
    RAISE EXCEPTION 'Denied changes must leave assignments unchanged';
  END IF;
  IF (SELECT count(*) FROM schichtzeit_assignment_guard_test WHERE user_id=developer AND machine=2)<>1
    OR EXISTS (SELECT 1 FROM schichtzeit_assignment_guard_test WHERE user_id=developer AND machine=1) THEN
    RAISE EXCEPTION 'Allowed changes must persist';
  END IF;
  PERFORM set_config('request.jwt.claim.sub','',true);
  PERFORM set_config('request.jwt.claims','{}',true);
END;
$$;
