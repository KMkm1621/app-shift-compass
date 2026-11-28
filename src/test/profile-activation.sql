-- Requires a privileged test connection (production functions prohibit RPC calls).
-- Executed through 0018_verify_profile_activation_guards during this fix.
-- Tests the installed triggers on temporary rows; nothing is persisted.
BEGIN;
CREATE TEMP TABLE activation_test_profiles (
  id uuid PRIMARY KEY,
  active boolean NOT NULL,
  display_name text NOT NULL DEFAULT ''
);
CREATE TRIGGER activation_test_guard BEFORE UPDATE ON activation_test_profiles
FOR EACH ROW EXECUTE FUNCTION public.guard_profile_activation();
CREATE TRIGGER activation_test_developer_guard BEFORE UPDATE OR DELETE ON activation_test_profiles
FOR EACH ROW EXECUTE FUNCTION public.protect_developer_profile();

DO $$
DECLARE
  worker uuid := '00000000-0000-4000-8000-000000000001';
  developer uuid;
  rejected boolean;
BEGIN
  SELECT p.id INTO developer FROM public.profiles p
  JOIN public.user_roles r ON r.user_id=p.id
  WHERE p.active AND r.role='entwicklung' LIMIT 1;
  IF developer IS NULL THEN RAISE EXCEPTION 'An active developer is required for this test'; END IF;
  IF EXISTS (SELECT 1 FROM public.user_roles WHERE user_id=worker) THEN
    RAISE EXCEPTION 'The temporary worker identifier must not have real roles';
  END IF;
  INSERT INTO activation_test_profiles (id, active) VALUES (worker, false), (developer, true);
  PERFORM set_config('request.jwt.claim.sub', worker::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub', worker)::text, true);

  rejected := false;
  BEGIN
    UPDATE activation_test_profiles SET active=true WHERE id=worker;
  EXCEPTION WHEN insufficient_privilege THEN rejected := true;
  END;
  IF NOT rejected OR (SELECT active FROM activation_test_profiles WHERE id=worker) THEN
    RAISE EXCEPTION 'A non-developer must not reactivate themselves';
  END IF;

  UPDATE activation_test_profiles SET display_name='Changed name' WHERE id=worker;
  IF (SELECT display_name FROM activation_test_profiles WHERE id=worker) <> 'Changed name' THEN
    RAISE EXCEPTION 'Unchanged activation must not block ordinary profile edits';
  END IF;

  PERFORM set_config('request.jwt.claim.sub', '', true);
  PERFORM set_config('request.jwt.claims', '{}', true);
  rejected := false;
  BEGIN
    UPDATE activation_test_profiles SET active=true WHERE id=worker;
  EXCEPTION WHEN insufficient_privilege THEN rejected := true;
  END;
  IF NOT rejected THEN RAISE EXCEPTION 'No caller must not grant activation'; END IF;

  PERFORM set_config('request.jwt.claim.sub', developer::text, true);
  PERFORM set_config('request.jwt.claims', jsonb_build_object('sub', developer)::text, true);
  UPDATE activation_test_profiles SET active=true WHERE id=worker;
  IF NOT (SELECT active FROM activation_test_profiles WHERE id=worker) THEN
    RAISE EXCEPTION 'An active developer must be able to activate a worker';
  END IF;
  UPDATE activation_test_profiles SET active=false WHERE id=worker;
  IF (SELECT active FROM activation_test_profiles WHERE id=worker) THEN
    RAISE EXCEPTION 'An active developer must be able to deactivate a worker';
  END IF;

  rejected := false;
  BEGIN
    UPDATE activation_test_profiles SET active=false WHERE id=developer;
  EXCEPTION WHEN insufficient_privilege THEN rejected := true;
  END;
  IF NOT rejected OR NOT (SELECT active FROM activation_test_profiles WHERE id=developer) THEN
    RAISE EXCEPTION 'Existing developer protection must still reject deactivation';
  END IF;
END;
$$;
ROLLBACK;