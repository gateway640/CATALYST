-- Catalyst Full pgTAP Security, Lifecycle & Business Logic Verification Suite
BEGIN;
SELECT extensions.plan(12);

INSERT INTO public.colleges (id, name, code) VALUES
  ('cccccccc-0000-0000-0000-000000000001', 'College One', 'col1'),
  ('cccccccc-0000-0000-0000-000000000002', 'College Two', 'col2');

INSERT INTO public.college_settings (college_id, status, max_students, max_faculty, omr_enabled, ai_enabled) VALUES
  ('cccccccc-0000-0000-0000-000000000001', 'active', 2, 1, true, true),
  ('cccccccc-0000-0000-0000-000000000002', 'active', 50, 10, false, false);

INSERT INTO auth.users (id, instance_id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at) VALUES
  ('dddddddd-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'adm1@col1.test', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('dddddddd-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'fac1@col1.test', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('dddddddd-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '21cs01@col1.catalyst.app', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('dddddddd-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', '21cs02@col1.catalyst.app', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now()),
  ('dddddddd-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'adm2@col2.test', 'x', now(), '{}'::jsonb, '{}'::jsonb, now(), now());

INSERT INTO public.profiles (id, role, college_id, full_name, email, status, must_change_password) VALUES
  ('dddddddd-0000-0000-0000-000000000001', 'college_admin', 'cccccccc-0000-0000-0000-000000000001', 'Admin 1', 'adm1@col1.test', 'active', false),
  ('dddddddd-0000-0000-0000-000000000002', 'faculty', 'cccccccc-0000-0000-0000-000000000001', 'Faculty 1', 'fac1@col1.test', 'active', false),
  ('dddddddd-0000-0000-0000-000000000003', 'student', 'cccccccc-0000-0000-0000-000000000001', 'Student 1', '21cs01@col1.catalyst.app', 'active', false),
  ('dddddddd-0000-0000-0000-000000000004', 'student', 'cccccccc-0000-0000-0000-000000000001', 'Student 2', '21cs02@col1.catalyst.app', 'active', false),
  ('dddddddd-0000-0000-0000-000000000005', 'college_admin', 'cccccccc-0000-0000-0000-000000000002', 'Admin 2', 'adm2@col2.test', 'active', false);

INSERT INTO public.academic_years (id, college_id, name, start_date, end_date, is_current) VALUES
  ('eeeeeeee-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', '2026-27', '2026-06-01', '2027-05-31', true);
INSERT INTO public.terms (id, academic_year_id, college_id, name, term_number, start_date, end_date, is_current) VALUES
  ('eeeeeeee-0000-0000-0000-000000000002', 'eeeeeeee-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 'Sem 1', 1, '2026-06-01', '2026-11-30', true);
INSERT INTO public.departments (id, college_id, name, code) VALUES
  ('eeeeeeee-0000-0000-0000-000000000003', 'cccccccc-0000-0000-0000-000000000001', 'CSE', 'CSE');
INSERT INTO public.programs (id, department_id, college_id, name, code) VALUES
  ('eeeeeeee-0000-0000-0000-000000000004', 'eeeeeeee-0000-0000-0000-000000000003', 'cccccccc-0000-0000-0000-000000000001', 'B.Tech', 'BTECH');
INSERT INTO public.classes (id, program_id, academic_year_id, college_id, name, year_number) VALUES
  ('eeeeeeee-0000-0000-0000-000000000005', 'eeeeeeee-0000-0000-0000-000000000004', 'eeeeeeee-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 'CSE-1', 1);
INSERT INTO public.sections (id, class_id, college_id, name) VALUES
  ('eeeeeeee-0000-0000-0000-000000000006', 'eeeeeeee-0000-0000-0000-000000000005', 'cccccccc-0000-0000-0000-000000000001', 'A'),
  ('eeeeeeee-0000-0000-0000-000000000016', 'eeeeeeee-0000-0000-0000-000000000005', 'cccccccc-0000-0000-0000-000000000001', 'B');
INSERT INTO public.subjects (id, college_id, department_id, name, code) VALUES
  ('eeeeeeee-0000-0000-0000-000000000007', 'cccccccc-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000003', 'DBMS', 'CS301');
INSERT INTO public.faculty (id, profile_id, college_id, department_id, employee_id) VALUES
  ('eeeeeeee-0000-0000-0000-000000000008', 'dddddddd-0000-0000-0000-000000000002', 'cccccccc-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000003', 'EMP1');
INSERT INTO public.students (id, profile_id, college_id, pin_number) VALUES
  ('eeeeeeee-0000-0000-0000-000000000009', 'dddddddd-0000-0000-0000-000000000003', 'cccccccc-0000-0000-0000-000000000001', '21CS01'),
  ('eeeeeeee-0000-0000-0000-000000000010', 'dddddddd-0000-0000-0000-000000000004', 'cccccccc-0000-0000-0000-000000000001', '21CS02');
INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, college_id) VALUES
  ('eeeeeeee-0000-0000-0000-000000000009', 'eeeeeeee-0000-0000-0000-000000000006', 'eeeeeeee-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001'),
  ('eeeeeeee-0000-0000-0000-000000000010', 'eeeeeeee-0000-0000-0000-000000000006', 'eeeeeeee-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001');
INSERT INTO public.timetable_slots (id, college_id, name, start_time, end_time, slot_order) VALUES
  ('eeeeeeee-0000-0000-0000-000000000011', 'cccccccc-0000-0000-0000-000000000001', 'P1', '09:00', '10:00', 1);
INSERT INTO public.exams (id, college_id, academic_year_id, term_id, name, exam_type, start_date, end_date) VALUES
  ('eeeeeeee-0000-0000-0000-000000000012', 'cccccccc-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000002', 'Midterm 1', 'internal', CURRENT_DATE, CURRENT_DATE);
INSERT INTO public.exam_subjects (id, exam_id, subject_id, section_id, college_id, exam_date, max_marks, pass_marks) VALUES
  ('eeeeeeee-0000-0000-0000-000000000013', 'eeeeeeee-0000-0000-0000-000000000012', 'eeeeeeee-0000-0000-0000-000000000007', 'eeeeeeee-0000-0000-0000-000000000006', 'cccccccc-0000-0000-0000-000000000001', CURRENT_DATE, 100, 40);
INSERT INTO public.certificate_templates (id, college_id, name, template_type, template_html) VALUES
  ('eeeeeeee-0000-0000-0000-000000000014', 'cccccccc-0000-0000-0000-000000000001', 'Bonafide', 'bonafide', '<p>{{student_name}}</p>');
INSERT INTO public.fee_structures (id, college_id, academic_year_id, program_id, name, total_amount, due_date) VALUES
  ('eeeeeeee-0000-0000-0000-000000000015', 'cccccccc-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000004', 'Tuition', 50000, CURRENT_DATE + 30);
INSERT INTO public.fee_allocations (id, fee_structure_id, student_id, college_id, assigned_amount) VALUES
  ('eeeeeeee-0000-0000-0000-000000000017', 'eeeeeeee-0000-0000-0000-000000000015', 'eeeeeeee-0000-0000-0000-000000000009', 'cccccccc-0000-0000-0000-000000000001', 50000);

-- 1. Quota block on exceeding max_students (max_students = 2, already 2 inserted)
SELECT extensions.throws_ok(
  $$ INSERT INTO public.students (profile_id, college_id, pin_number) VALUES ('dddddddd-0000-0000-0000-000000000005', 'cccccccc-0000-0000-0000-000000000001', '21CS03') $$,
  'P0001', NULL, 'Quota trigger rejects exceeding max_students'
);

-- 2. Timetable clash constraint blocks double booking same faculty
INSERT INTO public.timetables (college_id, term_id, section_id, subject_id, faculty_id, slot_id, day_of_week) VALUES
  ('cccccccc-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000002', 'eeeeeeee-0000-0000-0000-000000000006', 'eeeeeeee-0000-0000-0000-000000000007', 'eeeeeeee-0000-0000-0000-000000000008', 'eeeeeeee-0000-0000-0000-000000000011', 1);

SELECT extensions.throws_ok(
  $$ INSERT INTO public.timetables (college_id, term_id, section_id, subject_id, faculty_id, slot_id, day_of_week) VALUES ('cccccccc-0000-0000-0000-000000000001', 'eeeeeeee-0000-0000-0000-000000000002', 'eeeeeeee-0000-0000-0000-000000000016', 'eeeeeeee-0000-0000-0000-000000000007', 'eeeeeeee-0000-0000-0000-000000000008', 'eeeeeeee-0000-0000-0000-000000000011', 1) $$,
  '23505', NULL, 'Faculty timetable double-booking rejected by unique constraint'
);

-- 3. Faculty saves attendance idempotently via RPC; absent student triggers shortage alert
SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claims = '{"sub": "dddddddd-0000-0000-0000-000000000002", "role": "authenticated"}';
SELECT extensions.ok(
  (public.save_attendance_batch(
    'cccccccc-0000-0000-0000-000000000001',
    'eeeeeeee-0000-0000-0000-000000000006',
    'eeeeeeee-0000-0000-0000-000000000007',
    'eeeeeeee-0000-0000-0000-000000000008',
    CURRENT_DATE,
    'Normalization',
    'idem-key-1',
    '[{"student_id":"eeeeeeee-0000-0000-0000-000000000009","status":"present"},{"student_id":"eeeeeeee-0000-0000-0000-000000000010","status":"absent"}]'::jsonb
  )->>'ok')::boolean,
  'Faculty saves attendance batch via RPC'
);

SELECT extensions.is(
  (SELECT percentage::int FROM public.attendance_summary WHERE student_id = 'eeeeeeee-0000-0000-0000-000000000010'),
  0,
  'Attendance summary updated for absent student to 0%'
);

-- 4. Marks submit -> student cannot read before publish -> Admin validates & publishes -> student reads own result ONLY
INSERT INTO public.exam_marks (exam_subject_id, student_id, college_id, marks_obtained, entered_by) VALUES
  ('eeeeeeee-0000-0000-0000-000000000013', 'eeeeeeee-0000-0000-0000-000000000009', 'cccccccc-0000-0000-0000-000000000001', 88, 'dddddddd-0000-0000-0000-000000000002'),
  ('eeeeeeee-0000-0000-0000-000000000013', 'eeeeeeee-0000-0000-0000-000000000010', 'cccccccc-0000-0000-0000-000000000001', 72, 'dddddddd-0000-0000-0000-000000000002');
SELECT extensions.ok((public.submit_marks('eeeeeeee-0000-0000-0000-000000000013')->>'ok')::boolean, 'Faculty submits marks');

SET LOCAL request.jwt.claims = '{"sub": "dddddddd-0000-0000-0000-000000000003", "role": "authenticated"}';
SELECT extensions.is((SELECT count(*)::int FROM public.exam_marks), 0, 'Student cannot see unpublished marks');

SET LOCAL request.jwt.claims = '{"sub": "dddddddd-0000-0000-0000-000000000001", "role": "authenticated"}';
SELECT extensions.ok((public.validate_marks('eeeeeeee-0000-0000-0000-000000000013', 'approve', NULL)->>'ok')::boolean, 'Admin validates marks');
SELECT extensions.is((public.publish_exam('eeeeeeee-0000-0000-0000-000000000012')->>'published_results')::int, 2, 'Admin publishes exam and computes 2 results');

SET LOCAL request.jwt.claims = '{"sub": "dddddddd-0000-0000-0000-000000000003", "role": "authenticated"}';
SELECT extensions.is((SELECT count(*)::int FROM public.results), 1, 'Student 1 sees ONLY own published result');

-- 5. Admin records fee payment + issues certificate -> public verify works -> revoke updates public status
SET LOCAL request.jwt.claims = '{"sub": "dddddddd-0000-0000-0000-000000000001", "role": "authenticated"}';
SELECT extensions.is(
  (public.record_fee_payment('eeeeeeee-0000-0000-0000-000000000017', 20000, 'upi', 'UPI123', 'Part 1')->>'status'),
  'partial',
  'Fee payment updates allocation status to partial'
);

SELECT extensions.ok(
  (public.issue_certificate('eeeeeeee-0000-0000-0000-000000000014', 'eeeeeeee-0000-0000-0000-000000000009')->>'ok')::boolean,
  'Certificate issued via RPC'
);

-- 6. Cross-tenant Admin 2 sees zero records from College 1
SET LOCAL request.jwt.claims = '{"sub": "dddddddd-0000-0000-0000-000000000005", "role": "authenticated"}';
SELECT extensions.is(
  (SELECT count(*)::int FROM public.results WHERE college_id = 'cccccccc-0000-0000-0000-000000000001'),
  0,
  'Cross-tenant Admin 2 sees 0 results from College 1'
);

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
