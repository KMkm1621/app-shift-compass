-- Regression test for the selected fault-update finding.
-- Execute through the database migration tool on a privileged connection.
-- Temporary rows only; never suspend or alter the owner account.
-- No suspended employee exists in this database. A non-member identity exercises
-- the same false membership guard while a permissive SELECT isolates UPDATE.
DO $$
DECLARE
  developer uuid;
  nonmember uuid := '00000000-0000-4000-8000-000000000003';
  guard_using text;
  guard_check text;
  changed integer;
BEGIN
  SELECT p.id INTO developer FROM public.profiles p
  JOIN public.user_roles r ON r.user_id=p.id
  WHERE p.active AND r.role='entwicklung' LIMIT 1;
  IF developer IS NULL THEN RAISE EXCEPTION 'Active developer fixture required'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles WHERE id=nonmember) THEN
    RAISE EXCEPTION 'Non-member fixture must not exist';
  END IF;

  SELECT qual, with_check INTO guard_using, guard_check FROM pg_policies
  WHERE schemaname='public' AND tablename='faults'
    AND policyname='active fault updates' AND permissive='RESTRICTIVE'
    AND cmd='UPDATE' AND roles=ARRAY['authenticated']::name[];
  IF guard_using IS DISTINCT FROM 'is_active_member()'
    OR guard_check IS DISTINCT FROM 'is_active_member()' THEN
    RAISE EXCEPTION 'Fault UPDATE must require active membership on old and new rows';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public'
    AND tablename='faults' AND policyname='faults update'
    AND qual='(is_lead() OR (reported_by = auth.uid()))'
    AND with_check='(is_lead() OR (reported_by = auth.uid()))') THEN
    RAISE EXCEPTION 'Existing leadership and ownership rules must remain unchanged';
  END IF;

  CREATE TEMP TABLE schichtzeit_fault_guard_test (
    id integer PRIMARY KEY, reported_by uuid NOT NULL, status text NOT NULL
  ) ON COMMIT DROP;
  INSERT INTO schichtzeit_fault_guard_test VALUES
    (1, developer, 'gemeldet'), (2, nonmember, 'gemeldet');
  GRANT SELECT, UPDATE ON schichtzeit_fault_guard_test TO authenticated;
  ALTER TABLE schichtzeit_fault_guard_test ENABLE ROW LEVEL SECURITY;
  CREATE POLICY test_read ON schichtzeit_fault_guard_test FOR SELECT TO authenticated USING (true);
  CREATE POLICY test_own_update ON schichtzeit_fault_guard_test FOR UPDATE TO authenticated
    USING (reported_by=auth.uid()) WITH CHECK (reported_by=auth.uid());
  -- Use the actual installed production guard, not a duplicate approximation.
  EXECUTE format('CREATE POLICY test_active_update ON schichtzeit_fault_guard_test
    AS RESTRICTIVE FOR UPDATE TO authenticated USING (%s) WITH CHECK (%s)',
    guard_using, guard_check);

  PERFORM set_config('request.jwt.claim.sub', developer::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub',developer)::text, true);
  IF NOT public.is_active_member() THEN RAISE EXCEPTION 'Active developer must remain active'; END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  UPDATE schichtzeit_fault_guard_test SET status='in Bearbeitung' WHERE id=1;
  GET DIAGNOSTICS changed=ROW_COUNT;
  IF changed<>1 THEN RAISE EXCEPTION 'Active owner must still update a fault'; END IF;
  EXECUTE 'RESET ROLE';

  PERFORM set_config('request.jwt.claim.sub', nonmember::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub',nonmember)::text, true);
  IF public.is_active_member() THEN RAISE EXCEPTION 'Non-member must be inactive'; END IF;
  EXECUTE 'SET LOCAL ROLE authenticated';
  UPDATE schichtzeit_fault_guard_test SET status='behoben' WHERE id=2;
  GET DIAGNOSTICS changed=ROW_COUNT;
  IF changed<>0 THEN RAISE EXCEPTION 'Inactive identity must not update its own fault'; END IF;
  EXECUTE 'RESET ROLE';
  IF (SELECT status FROM schichtzeit_fault_guard_test WHERE id=2)<>'gemeldet' THEN
    RAISE EXCEPTION 'Denied update must leave fault unchanged';
  END IF;
  IF (SELECT status FROM schichtzeit_fault_guard_test WHERE id=1)<>'in Bearbeitung' THEN
    RAISE EXCEPTION 'Allowed update must persist';
  END IF;
  PERFORM set_config('request.jwt.claim.sub','',true);
  PERFORM set_config('request.jwt.claims','{}',true);
END;
$$;