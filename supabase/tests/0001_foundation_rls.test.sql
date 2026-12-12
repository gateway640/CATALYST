-- Catalyst Phase 1 pgTAP Security, Multi-Tenancy, Anti-Escalation & Maintenance Mode Tests
-- Runs inside a transaction and rolls back so test fixtures leave zero state behind.

BEGIN;
SELECT extensions.plan(15);

-- Setup synthetic auth.users + colleges + profiles inside rolled-back transaction
INSERT INTO public.colleges (id, name, code) VALUES
  ('aaaaaaaa-0000-0000-0000-000000000001', 'Test College Alpha', 'tca'),
  ('aaaaaaaa-0000-0000-0000-000000000002', 'Test College Beta', 'tcb');

INSERT INTO public.college_settings (college_id, status) VALUES
  ('aaaaaaaa-0000-0000-0000-000000000001', 'active'),
  ('aaaaaaaa-0000-0000-0000-000000000002', 'active');

INSERT INTO auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
VALUES
  ('bbbbbbbb-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'super@catalyst.test', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('bbbbbbbb-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'admin_a@tca.test', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('bbbbbbbb-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '21cs001@tca.catalyst.app', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('bbbbbbbb-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '21cs002@tca.catalyst.app', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('bbbbbbbb-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'admin_b@tcb.test', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now());

INSERT INTO public.profiles (id, role, college_id, full_name, email, status, must_change_password)
VALUES
  ('bbbbbbbb-0000-0000-0000-000000000001', 'super_admin', NULL, 'Root Super Admin', 'super@catalyst.test', 'active', false),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'college_admin', 'aaaaaaaa-0000-0000-0000-000000000001', 'Admin Alpha', 'admin_a@tca.test', 'active', false),
  ('bbbbbbbb-0000-0000-0000-000000000003', 'student', 'aaaaaaaa-0000-0000-0000-000000000001', 'Student Alpha 1', '21cs001@tca.catalyst.app', 'active', false),
  ('bbbbbbbb-0000-0000-0000-000000000004', 'student', 'aaaaaaaa-0000-0000-0000-000000000001', 'Student Alpha 2', '21cs002@tca.catalyst.app', 'active', false),
  ('bbbbbbbb-0000-0000-0000-000000000005', 'college_admin', 'aaaaaaaa-0000-0000-0000-000000000002', 'Admin Beta', 'admin_b@tcb.test', 'active', false);

INSERT INTO public.admins (id, college_id, is_primary) VALUES
  ('bbbbbbbb-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-000000000001', true),
  ('bbbbbbbb-0000-0000-0000-000000000005', 'aaaaaaaa-0000-0000-0000-000000000002', true);

-- Test 1: Super Admin sees both test colleges
SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000001", "role": "authenticated"}';
SELECT extensions.is(
  (SELECT count(*)::int FROM public.colleges WHERE id IN ('aaaaaaaa-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000002')),
  2,
  'Super Admin can see both College Alpha and College Beta'
);

-- Test 2: College Admin Alpha cannot see College Beta
SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000002", "role": "authenticated"}';
SELECT extensions.is(
  (SELECT count(*)::int FROM public.colleges WHERE id = 'aaaaaaaa-0000-0000-0000-000000000002'),
  0,
  'College Admin Alpha cannot see College Beta'
);

-- Test 3: College Admin Alpha cannot see College Beta profiles
SELECT extensions.is(
  (SELECT count(*)::int FROM public.profiles WHERE college_id = 'aaaaaaaa-0000-0000-0000-000000000002'),
  0,
  'College Admin Alpha cannot see College Beta profiles'
);

-- Test 4: College Admin Alpha can see own college audit logs, NOT College Beta audit logs
SELECT extensions.ok(
  (SELECT count(*) FROM public.audit_logs WHERE college_id = 'aaaaaaaa-0000-0000-0000-000000000001') > 0,
  'College Admin Alpha sees own college audit logs'
);
SELECT extensions.is(
  (SELECT count(*)::int FROM public.audit_logs WHERE college_id = 'aaaaaaaa-0000-0000-0000-000000000002'),
  0,
  'College Admin Alpha cannot see College Beta audit logs'
);

-- Test 6: Student 1 can see ONLY own profile, NOT Student 2
SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000003", "role": "authenticated"}';
SELECT extensions.is(
  (SELECT count(*)::int FROM public.profiles WHERE id IN ('bbbbbbbb-0000-0000-0000-000000000003', 'bbbbbbbb-0000-0000-0000-000000000004')),
  1,
  'Student 1 sees only own profile and not Student 2'
);

-- Test 7: Student cannot see audit_logs
SELECT extensions.is(
  (SELECT count(*)::int FROM public.audit_logs),
  0,
  'Student cannot read audit_logs'
);

-- Test 8: Student cannot escalate role to super_admin
SELECT extensions.throws_ok(
  $$ UPDATE public.profiles SET role = 'super_admin', college_id = NULL WHERE id = 'bbbbbbbb-0000-0000-0000-000000000003' $$,
  '42501',
  NULL,
  'Student role escalation to super_admin is rejected with 42501'
);

-- Test 9: College Admin cannot escalate role to super_admin
SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000002", "role": "authenticated"}';
SELECT extensions.throws_ok(
  $$ UPDATE public.profiles SET role = 'super_admin', college_id = NULL WHERE id = 'bbbbbbbb-0000-0000-0000-000000000002' $$,
  '42501',
  NULL,
  'College Admin role escalation to super_admin is rejected with 42501'
);

-- Test 10: College Admin cannot create a college
SELECT extensions.throws_ok(
  $$ INSERT INTO public.colleges (name, code) VALUES ('Rogue College', 'rogue') $$,
  '42501',
  NULL,
  'College Admin cannot insert into colleges'
);

-- Test 11: Audit logs cannot be updated or deleted even by postgres role
RESET ROLE;
SELECT extensions.throws_ok(
  $$ DELETE FROM public.audit_logs $$,
  '42501',
  NULL,
  'audit_logs rejects DELETE (append-only)'
);

-- Test 12: Global Maintenance Mode blocks College Admin & Student, allows Super Admin
UPDATE public.platform_settings SET maintenance_enabled = true WHERE id = 1;

SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000002", "role": "authenticated"}';
SELECT extensions.is(
  (SELECT count(*)::int FROM public.colleges),
  0,
  'Global maintenance blocks College Admin from reading colleges'
);

SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000001", "role": "authenticated"}';
SELECT extensions.ok(
  (SELECT count(*) FROM public.colleges) >= 2,
  'Super Admin continues working during global maintenance'
);

-- Test 14: Per-College Maintenance Mode blocks College Alpha Admin, allows College Beta Admin
RESET ROLE;
UPDATE public.platform_settings SET maintenance_enabled = false WHERE id = 1;
UPDATE public.college_settings SET maintenance_enabled = true WHERE college_id = 'aaaaaaaa-0000-0000-0000-000000000001';

SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000002", "role": "authenticated"}';
SELECT extensions.is(
  (SELECT count(*)::int FROM public.profiles),
  0,
  'Per-college maintenance blocks College Alpha user from profiles'
);

SET LOCAL request.jwt.claims = '{"sub": "bbbbbbbb-0000-0000-0000-000000000005", "role": "authenticated"}';
SELECT extensions.ok(
  (SELECT count(*) FROM public.colleges WHERE id = 'aaaaaaaa-0000-0000-0000-000000000002') = 1,
  'College Beta continues operating while College Alpha is in maintenance'
);

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
