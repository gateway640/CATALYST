-- supabase/tests/0002_academic_people.test.sql
-- Database RLS & Quota Verification Tests for Phase 2

BEGIN;
SELECT plan(10);

-- Setup test variables
DECLARE
    v_college_id UUID := gen_random_uuid();
    v_college_admin_id UUID := gen_random_uuid();
    v_faculty_user_id UUID := gen_random_uuid();
    v_student_user_id UUID := gen_random_uuid();
    v_acad_year_id UUID;
    v_dept_id UUID;
    v_prog_id UUID;
    v_class_id UUID;
    v_sec_id UUID;
    v_subject_id UUID;
    v_faculty_id UUID;
    v_student_id UUID;
BEGIN

-- 1. Create College & Quotas
INSERT INTO public.colleges (id, code, name, status)
VALUES (v_college_id, 'TESTCOLLEGE', 'Test University', 'active');

INSERT INTO public.college_settings (college_id, max_students, max_faculty)
VALUES (v_college_id, 1, 1);

-- 2. Create Users in Auth & Profiles
INSERT INTO public.profiles (id, college_id, role, full_name, email)
VALUES 
    (v_college_admin_id, v_college_id, 'college_admin', 'Admin User', 'admin@testcollege.edu'),
    (v_faculty_user_id, v_college_id, 'faculty', 'Prof Smith', 'smith@testcollege.edu'),
    (v_student_user_id, v_college_id, 'student', 'Student Doe', '21031A0501@testcollege.catalyst.app');

INSERT INTO public.admins (profile_id, college_id, role_type)
VALUES (v_college_admin_id, v_college_id, 'college_admin');

-- Test 1: College Admin can create academic year
SET LOCAL ROLE authenticated;
SET LOCAL "request.jwt.claim.sub" = v_college_admin_id;

INSERT INTO public.academic_years (college_id, name, start_date, end_date, is_current)
VALUES (v_college_id, '2025-2026', '2025-06-01', '2026-05-31', true)
RETURNING id INTO v_acad_year_id;

SELECT is(
    (SELECT count(*)::int FROM public.academic_years WHERE id = v_acad_year_id),
    1,
    'College Admin can create academic year'
);

-- Test 2: Create Department & Program
INSERT INTO public.departments (college_id, name, code)
VALUES (v_college_id, 'Computer Science', 'CSE')
RETURNING id INTO v_dept_id;

INSERT INTO public.programs (department_id, college_id, name, code)
VALUES (v_dept_id, v_college_id, 'Bachelor of Technology', 'B.Tech')
RETURNING id INTO v_prog_id;

SELECT is(
    (SELECT count(*)::int FROM public.programs WHERE id = v_prog_id),
    1,
    'College Admin can create department and program'
);

-- Test 3: Create Class and Section
INSERT INTO public.classes (program_id, academic_year_id, college_id, name, year_number)
VALUES (v_prog_id, v_acad_year_id, v_college_id, 'B.Tech CSE Year 1', 1)
RETURNING id INTO v_class_id;

INSERT INTO public.sections (class_id, college_id, name, capacity)
VALUES (v_class_id, v_college_id, 'Section A', 60)
RETURNING id INTO v_sec_id;

SELECT is(
    (SELECT count(*)::int FROM public.sections WHERE id = v_sec_id),
    1,
    'College Admin can create class and section'
);

-- Test 4: Create Faculty within quota (max = 1)
INSERT INTO public.faculty (profile_id, college_id, department_id, employee_id, designation)
VALUES (v_faculty_user_id, v_college_id, v_dept_id, 'EMP001', 'Assistant Professor')
RETURNING id INTO v_faculty_id;

SELECT is(
    (SELECT count(*)::int FROM public.faculty WHERE id = v_faculty_id),
    1,
    'College Admin can create faculty within quota'
);

-- Test 5: Exceed Faculty quota should throw exception
DECLARE
    v_extra_user UUID := gen_random_uuid();
    v_exceeded BOOLEAN := false;
BEGIN
    INSERT INTO public.profiles (id, college_id, role, full_name, email)
    VALUES (v_extra_user, v_college_id, 'faculty', 'Prof Extra', 'extra@testcollege.edu');

    BEGIN
        INSERT INTO public.faculty (profile_id, college_id, department_id, employee_id, designation)
        VALUES (v_extra_user, v_college_id, v_dept_id, 'EMP002', 'Lecturer');
    EXCEPTION WHEN OTHERS THEN
        v_exceeded := true;
    END;

    SELECT is(v_exceeded, true, 'Faculty quota trigger correctly blocks exceeding max_faculty');
END;

-- Test 6: Create Student within quota (max = 1)
INSERT INTO public.students (profile_id, college_id, pin_number, admission_number)
VALUES (v_student_user_id, v_college_id, '21031A0501', 'ADM001')
RETURNING id INTO v_student_id;

SELECT is(
    (SELECT count(*)::int FROM public.students WHERE id = v_student_id),
    1,
    'College Admin can create student within quota'
);

-- Test 7: Exceed Student quota should throw exception
DECLARE
    v_extra_student UUID := gen_random_uuid();
    v_exceeded BOOLEAN := false;
BEGIN
    INSERT INTO public.profiles (id, college_id, role, full_name, email)
    VALUES (v_extra_student, v_college_id, 'student', 'Extra Student', 'extra_stu@testcollege.catalyst.app');

    BEGIN
        INSERT INTO public.students (profile_id, college_id, pin_number, admission_number)
        VALUES (v_extra_student, v_college_id, '21031A0502', 'ADM002');
    EXCEPTION WHEN OTHERS THEN
        v_exceeded := true;
    END;

    SELECT is(v_exceeded, true, 'Student quota trigger correctly blocks exceeding max_students');
END;

-- Test 8: Enroll Student in Section
INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, college_id, roll_number)
VALUES (v_student_id, v_sec_id, v_acad_year_id, v_college_id, '01');

SELECT is(
    (SELECT count(*)::int FROM public.class_enrollments WHERE student_id = v_student_id),
    1,
    'Student successfully enrolled in section'
);

-- Test 9: Student can only view own enrollment, not others
SET LOCAL ROLE authenticated;
SET LOCAL "request.jwt.claim.sub" = v_student_user_id;

SELECT is(
    (SELECT count(*)::int FROM public.class_enrollments),
    1,
    'Student can read their own class enrollment'
);

-- Test 10: Faculty can view department directory & enrolled students
SET LOCAL ROLE authenticated;
SET LOCAL "request.jwt.claim.sub" = v_faculty_user_id;

SELECT is(
    (SELECT count(*)::int FROM public.students WHERE college_id = v_college_id),
    1,
    'Faculty can view active students of their college'
);

END;
SELECT * FROM finish();
ROLLBACK;
