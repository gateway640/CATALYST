-- Catalyst RLS & Single-College -> Multi-School Security Verification Suite
-- Run inside a rolled-back transaction against a live/local database with sample or seed rows.

BEGIN;

-- 1. Create two isolated test schools inside the transaction
INSERT INTO public.schools (id, name, code, status, omr_enabled, ai_enabled)
VALUES
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Test School Alpha', 'tsalpha', 'active', true, true),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'Test School Beta', 'tsbeta', 'active', false, false);

INSERT INTO public.departments (id, school_id, name, code)
VALUES
  ('aaaaaaaa-1111-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'Alpha CSE', 'ACSE'),
  ('bbbbbbbb-1111-0000-0000-000000000002', 'bbbbbbbb-0000-0000-0000-000000000002', 'Beta ECE', 'BECE');

-- 2. Verify institution singleton constraint prevents second row
DO $$
BEGIN
  BEGIN
    INSERT INTO public.institution (id, name, short_code) VALUES (2, 'Second College', 'SEC');
    RAISE EXCEPTION 'FAIL: Second institution row must be rejected';
  EXCEPTION WHEN check_violation THEN
    NULL; -- Expected
  END;
END $$;

-- 3. Verify profile constraint enforces NULL school_id for super_admin & NOT NULL for others
DO $$
BEGIN
  BEGIN
    INSERT INTO auth.users (id, email) VALUES ('cccccccc-0000-0000-0000-000000000001', 'bad.sa@example.test');
    INSERT INTO public.profiles (id, role, school_id, full_name, status)
    VALUES ('cccccccc-0000-0000-0000-000000000001', 'super_admin', 'aaaaaaaa-0000-0000-0000-000000000001', 'Bad SA', 'active');
    RAISE EXCEPTION 'FAIL: super_admin with school_id must be rejected';
  EXCEPTION WHEN check_violation THEN
    NULL; -- Expected
  END;
END $$;

-- 4. Verify School Admin for Alpha cannot read Beta's department under RLS
INSERT INTO auth.users (id, email) VALUES
  ('dddddddd-0000-0000-0000-000000000001', 'admin.alpha@example.test'),
  ('dddddddd-0000-0000-0000-000000000002', 'admin.beta@example.test');

INSERT INTO public.profiles (id, role, school_id, full_name, status) VALUES
  ('dddddddd-0000-0000-0000-000000000001', 'school_admin', 'aaaaaaaa-0000-0000-0000-000000000001', 'Alpha Dean', 'active'),
  ('dddddddd-0000-0000-0000-000000000002', 'school_admin', 'bbbbbbbb-0000-0000-0000-000000000002', 'Beta Dean', 'active');

DO $$
DECLARE
  v_cnt int;
BEGIN
  PERFORM set_config('role', 'authenticated', true);
  PERFORM set_config('request.jwt.claims', '{"sub":"dddddddd-0000-0000-0000-000000000001","role":"authenticated"}', true);

  SELECT COUNT(*) INTO v_cnt FROM public.fee_structures WHERE school_id = 'bbbbbbbb-0000-0000-0000-000000000002';
  IF v_cnt <> 0 THEN
    RAISE EXCEPTION 'FAIL: Alpha school admin read Beta data';
  END IF;

  -- Verify School Admin cannot mutate protected school feature flags (trigger blocks)
  BEGIN
    UPDATE public.schools SET ai_enabled = false WHERE id = 'aaaaaaaa-0000-0000-0000-000000000001';
    RAISE EXCEPTION 'FAIL: School Admin mutated school feature flag';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL; -- Expected 42501
  END;

  -- Verify School Admin cannot escalate own role in profiles
  BEGIN
    UPDATE public.profiles SET role = 'super_admin', school_id = NULL WHERE id = 'dddddddd-0000-0000-0000-000000000001';
    RAISE EXCEPTION 'FAIL: School Admin escalated own role';
  EXCEPTION WHEN insufficient_privilege THEN
    NULL; -- Expected 42501
  END;

  -- Verify maintenance blocks School Admin reads/writes on schools-owned restricted tables
  PERFORM set_config('role', 'postgres', true);
  UPDATE public.schools SET maintenance_enabled = true WHERE id = 'aaaaaaaa-0000-0000-0000-000000000001';

  PERFORM set_config('role', 'authenticated', true);
  PERFORM set_config('request.jwt.claims', '{"sub":"dddddddd-0000-0000-0000-000000000001","role":"authenticated"}', true);
  IF NOT private.is_blocked_by_maintenance('aaaaaaaa-0000-0000-0000-000000000001') THEN
    RAISE EXCEPTION 'FAIL: Maintenance flag did not block School Alpha admin';
  END IF;
END $$;

ROLLBACK;
