-- supabase/tests/0003_attendance_timetable.test.sql
-- Database Security Tests for Attendance, Timetable & Leaves

BEGIN;
SELECT plan(6);

DECLARE
    v_college_id UUID := gen_random_uuid();
    v_college_admin_id UUID := gen_random_uuid();
    v_faculty_id UUID := gen_random_uuid();
    v_student_id UUID := gen_random_uuid();
    v_slot_id UUID;
    v_session_id UUID;
BEGIN

-- Setup College and Profiles
INSERT INTO public.colleges (id, code, name, status)
VALUES (v_college_id, 'ATTTEST', 'Attendance Test University', 'active');

INSERT INTO public.profiles (id, college_id, role, full_name, email)
VALUES 
    (v_college_admin_id, v_college_id, 'college_admin', 'Admin User', 'admin@atttest.edu'),
    (v_faculty_id, v_college_id, 'faculty', 'Prof Turing', 'turing@atttest.edu'),
    (v_student_id, v_college_id, 'student', 'Student Bob', '21031A0502@atttest.catalyst.app');

-- Test 1: College Admin can create timetable slot
SET LOCAL ROLE authenticated;
SET LOCAL "request.jwt.claim.sub" = v_college_admin_id;

INSERT INTO public.timetable_slots (college_id, name, start_time, end_time, slot_order)
VALUES (v_college_id, 'Period 1', '09:00', '10:00', 1)
RETURNING id INTO v_slot_id;

SELECT is(
    (SELECT count(*)::int FROM public.timetable_slots WHERE id = v_slot_id),
    1,
    'College Admin can create timetable slot'
);

-- Test 2: Faculty can insert attendance session
SET LOCAL ROLE authenticated;
SET LOCAL "request.jwt.claim.sub" = v_faculty_id;

-- Create minimal dept & section as admin context first
SET LOCAL "request.jwt.claim.sub" = v_college_admin_id;
DECLARE
    v_dept_id UUID := gen_random_uuid();
    v_prog_id UUID := gen_random_uuid();
    v_class_id UUID := gen_random_uuid();
    v_sec_id UUID := gen_random_uuid();
    v_sub_id UUID := gen_random_uuid();
    v_fac_record_id UUID := gen_random_uuid();
    v_stu_record_id UUID := gen_random_uuid();
    v_acad_id UUID := gen_random_uuid();
BEGIN
    INSERT INTO public.academic_years (id, college_id, name, start_date, end_date, is_current)
    VALUES (v_acad_id, v_college_id, '2025-2026', '2025-06-01', '2026-05-31', true);

    INSERT INTO public.departments (id, college_id, name, code)
    VALUES (v_dept_id, v_college_id, 'CS Dept', 'CS');

    INSERT INTO public.programs (id, department_id, college_id, name, code)
    VALUES (v_prog_id, v_dept_id, v_college_id, 'B.Tech CS', 'BTCS');

    INSERT INTO public.classes (id, program_id, academic_year_id, college_id, name, year_number)
    VALUES (v_class_id, v_prog_id, v_acad_id, v_college_id, 'Year 1', 1);

    INSERT INTO public.sections (id, class_id, college_id, name)
    VALUES (v_sec_id, v_class_id, v_college_id, 'Sec A');

    INSERT INTO public.subjects (id, college_id, department_id, name, code)
    VALUES (v_sub_id, v_college_id, v_dept_id, 'Python 101', 'CS101');

    INSERT INTO public.faculty (id, profile_id, college_id, department_id, employee_id)
    VALUES (v_fac_record_id, v_faculty_id, v_college_id, v_dept_id, 'EMP_ATT_1');

    INSERT INTO public.students (id, profile_id, college_id, pin_number)
    VALUES (v_stu_record_id, v_student_id, v_college_id, '21031A0502');

    -- Switch to Faculty
    SET LOCAL "request.jwt.claim.sub" = v_faculty_id;

    INSERT INTO public.attendance_sessions (college_id, section_id, subject_id, faculty_id, session_date)
    VALUES (v_college_id, v_sec_id, v_sub_id, v_fac_record_id, CURRENT_DATE)
    RETURNING id INTO v_session_id;

    SELECT is(
        (SELECT count(*)::int FROM public.attendance_sessions WHERE id = v_session_id),
        1,
        'Faculty can create attendance session for assigned college'
    );

    -- Test 3: Faculty can record attendance
    INSERT INTO public.attendance_records (session_id, student_id, college_id, status, marked_by)
    VALUES (v_session_id, v_stu_record_id, v_college_id, 'present', v_faculty_id);

    SELECT is(
        (SELECT count(*)::int FROM public.attendance_records WHERE session_id = v_session_id),
        1,
        'Faculty can record attendance for student'
    );

    -- Test 4: Student can view their own record
    SET LOCAL "request.jwt.claim.sub" = v_student_id;

    SELECT is(
        (SELECT count(*)::int FROM public.attendance_records WHERE student_id = v_stu_record_id),
        1,
        'Student can view their own attendance record'
    );

    -- Test 5: Student cannot insert attendance records
    DECLARE
        v_unauthorized BOOLEAN := false;
    BEGIN
        BEGIN
            INSERT INTO public.attendance_records (session_id, student_id, college_id, status, marked_by)
            VALUES (v_session_id, v_stu_record_id, v_college_id, 'present', v_student_id);
        EXCEPTION WHEN OTHERS THEN
            v_unauthorized := true;
        END;

        SELECT is(v_unauthorized, true, 'Student cannot mark attendance records');
    END;

    -- Test 6: User can apply for leave
    INSERT INTO public.leave_requests (college_id, applicant_id, applicant_role, start_date, end_date, reason)
    VALUES (v_college_id, v_student_id, 'student', CURRENT_DATE, CURRENT_DATE + 1, 'Medical reason');

    SELECT is(
        (SELECT count(*)::int FROM public.leave_requests WHERE applicant_id = v_student_id),
        1,
        'Student can submit leave request'
    );
END;

END;
SELECT * FROM finish();
ROLLBACK;
