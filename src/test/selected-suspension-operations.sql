-- Checks all 14 operation guards for the 12 selected findings.
-- Run through the database migration tool on a privileged connection.
-- Only temporary rows are used; no real account or settled record is changed.
-- A non-member JWT tests inactive membership because no suspended employee
-- account is available. Browser sign-in with a temporary test user failed.
DO $$
DECLARE
  developer uuid;
  nonmember uuid := '00000000-0000-4000-8000-000000000004';
  test_case record;
  guard_using text;
  guard_check text;
  fixture text;
  changed integer;
  rejected boolean;
  case_number integer := 0;
BEGIN
  SELECT p.id INTO developer FROM public.profiles p
  JOIN public.user_roles r ON r.user_id=p.id
  WHERE p.active AND r.role='entwicklung' LIMIT 1;
  IF developer IS NULL THEN RAISE EXCEPTION 'Active developer fixture required'; END IF;
  IF EXISTS (SELECT 1 FROM public.profiles WHERE id=nonmember) THEN
    RAISE EXCEPTION 'Non-member fixture must not exist';
  END IF;

  FOR test_case IN SELECT * FROM (VALUES
    ('machines','INSERT','active machine inserts'),
    ('machines','UPDATE','active machine updates'),
    ('work_breaks','SELECT','active break reads'),
    ('work_breaks','INSERT','active break inserts'),
    ('work_breaks','UPDATE','active break updates'),
    ('work_breaks','DELETE','active break deletes'),
    ('work_entries','INSERT','active work inserts'),
    ('work_entries','UPDATE','active work updates'),
    ('work_entries','DELETE','active work deletes'),
    ('messages','INSERT','active message inserts'),
    ('messages','DELETE','active message deletes'),
    ('reports','INSERT','active report inserts'),
    ('reports','UPDATE','active report updates'),
    ('faults','INSERT','active fault inserts')
  ) AS cases(table_name, command, policy_name) LOOP
    case_number := case_number+1;
    SELECT qual, with_check INTO guard_using, guard_check FROM pg_policies
    WHERE schemaname='public' AND tablename=test_case.table_name
      AND policyname=test_case.policy_name AND permissive='RESTRICTIVE'
      AND cmd=test_case.command AND roles=ARRAY['authenticated']::name[];
    IF NOT FOUND THEN RAISE EXCEPTION 'Missing guard: %',test_case.policy_name; END IF;
    IF test_case.command IN ('SELECT','UPDATE','DELETE')
      AND guard_using IS DISTINCT FROM 'is_active_member()' THEN
      RAISE EXCEPTION 'Missing old-row guard: %',test_case.policy_name;
    END IF;
    IF test_case.command IN ('INSERT','UPDATE')
      AND guard_check IS DISTINCT FROM 'is_active_member()' THEN
      RAISE EXCEPTION 'Missing new-row guard: %',test_case.policy_name;
    END IF;

    fixture := 'suspension_guard_fixture_'||case_number;
    EXECUTE format('CREATE TEMP TABLE %I (id integer PRIMARY KEY,
      owner_id uuid NOT NULL, value integer NOT NULL) ON COMMIT DROP',fixture);
    EXECUTE format('INSERT INTO %I VALUES (1,$1,0),(2,$2,0)',fixture) USING developer,nonmember;
    EXECUTE format('GRANT SELECT,INSERT,UPDATE,DELETE ON %I TO authenticated',fixture);
    EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY',fixture);
    EXECUTE format('CREATE POLICY own_rows ON %I FOR ALL TO authenticated
      USING (owner_id=auth.uid()) WITH CHECK (owner_id=auth.uid())',fixture);
    -- Copy the installed production guard for just this operation. The
    -- permissive read isolates write guards from already-restricted reads.
    EXECUTE format('CREATE POLICY active_operation ON %I AS RESTRICTIVE
      FOR %s TO authenticated%s%s',fixture,test_case.command,
      CASE WHEN guard_using IS NULL THEN '' ELSE ' USING ('||guard_using||')' END,
      CASE WHEN guard_check IS NULL THEN '' ELSE ' WITH CHECK ('||guard_check||')' END);

    PERFORM set_config('request.jwt.claim.sub',developer::text,true);
    PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',developer)::text,true);
    IF NOT public.is_active_member() THEN RAISE EXCEPTION 'Active account rejected'; END IF;
    EXECUTE 'SET LOCAL ROLE authenticated';
    CASE test_case.command
      WHEN 'SELECT' THEN EXECUTE format('SELECT count(*) FROM %I WHERE id=1',fixture) INTO changed;
      WHEN 'INSERT' THEN
        EXECUTE format('INSERT INTO %I VALUES (3,auth.uid(),1)',fixture);
        GET DIAGNOSTICS changed=ROW_COUNT;
      WHEN 'UPDATE' THEN
        EXECUTE format('UPDATE %I SET value=1 WHERE id=1',fixture);
        GET DIAGNOSTICS changed=ROW_COUNT;
      WHEN 'DELETE' THEN
        EXECUTE format('DELETE FROM %I WHERE id=1',fixture);
        GET DIAGNOSTICS changed=ROW_COUNT;
    END CASE;
    EXECUTE 'RESET ROLE';
    IF changed<>1 THEN RAISE EXCEPTION 'Active operation denied: %',test_case.policy_name; END IF;

    PERFORM set_config('request.jwt.claim.sub',nonmember::text,true);
    PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',nonmember)::text,true);
    IF public.is_active_member() THEN RAISE EXCEPTION 'Inactive fixture gained membership'; END IF;
    EXECUTE 'SET LOCAL ROLE authenticated';
    CASE test_case.command
      WHEN 'SELECT' THEN EXECUTE format('SELECT count(*) FROM %I WHERE id=2',fixture) INTO changed;
      WHEN 'INSERT' THEN
        rejected := false;
        BEGIN
          EXECUTE format('INSERT INTO %I VALUES (4,auth.uid(),1)',fixture);
        EXCEPTION WHEN insufficient_privilege THEN rejected := true;
        END;
        IF NOT rejected THEN RAISE EXCEPTION 'Inactive insert allowed: %',test_case.policy_name; END IF;
        changed := 0;
      WHEN 'UPDATE' THEN
        EXECUTE format('UPDATE %I SET value=1 WHERE id=2',fixture);
        GET DIAGNOSTICS changed=ROW_COUNT;
      WHEN 'DELETE' THEN
        EXECUTE format('DELETE FROM %I WHERE id=2',fixture);
        GET DIAGNOSTICS changed=ROW_COUNT;
    END CASE;
    EXECUTE 'RESET ROLE';
    IF changed<>0 THEN RAISE EXCEPTION 'Inactive operation allowed: %',test_case.policy_name; END IF;
    EXECUTE format('SELECT count(*) FROM %I WHERE id=2 AND value=0',fixture) INTO changed;
    IF changed<>1 THEN RAISE EXCEPTION 'Denied operation changed existing row: %',test_case.policy_name; END IF;
  END LOOP;
  IF case_number<>14 THEN RAISE EXCEPTION 'Expected 14 independent operation tests'; END IF;
  PERFORM set_config('request.jwt.claim.sub','',true);
  PERFORM set_config('request.jwt.claims','{}',true);
END;
$$;