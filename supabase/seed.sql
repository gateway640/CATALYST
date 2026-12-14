-- Catalyst Development Seed Data (NEVER deploy automatically in production migrations)
-- Single Fixed College -> Multi-School -> Departments -> Programs -> Classes -> Sections -> Subjects
-- Idempotent: safe to run repeatedly on dev/staging after initial user provisioning.

-- 1. Core College Identity & Settings
INSERT INTO public.institution (id, name, short_code, contact_email, pin_length)
VALUES (1, 'Godavari Global University', 'GGU', 'info@ggu.edu.in', 10)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.institution_settings (
  id, attendance_threshold_pct, attendance_edit_window_hours,
  allow_school_policy_overrides, require_super_admin_result_approval, cross_school_approval_mode
)
VALUES (1, 75.00, 24, false, false, 'either_or_super')
ON CONFLICT (id) DO NOTHING;

-- 2. Schools across GGU
INSERT INTO public.schools (name, code, description, status, omr_enabled, ai_enabled, quizzes_enabled, fees_enabled, certificates_enabled, admissions_enabled, hostel_enabled, transport_enabled, library_enabled, placements_enabled, max_students, max_faculty)
VALUES
  ('School of Computing & Engineering', 'scse', 'Computer Science, AI, Data Science & IT Engineering', 'active', true, true, true, true, true, true, true, true, true, true, 1800, 140),
  ('School of Electronics & Communication', 'sece', 'VLSI, Embedded Systems, ECE & EEE Engineering', 'active', true, true, true, true, true, true, true, true, true, true, 1200, 90),
  ('School of Management Studies', 'smgt', 'BBA, MBA Analytics & FinTech Programs', 'active', true, true, true, true, true, true, true, true, true, true, 800, 60)
ON CONFLICT (code) DO NOTHING;

-- 3. Rich Ecosystem Seed inside DO block resolving dynamic IDs cleanly
DO $$
DECLARE
  v_sa_uid uuid;
  v_admin_uid uuid;
  v_scse_id uuid;
  v_sece_id uuid;
  v_smgt_id uuid;

  v_cse_dept uuid;
  v_ece_dept uuid;
  v_mgt_dept uuid;

  v_ay_id uuid;
  v_term1_id uuid;
  v_term2_id uuid;

  v_prog_cse uuid;
  v_prog_ece uuid;
  v_class_cse3 uuid;
  v_sec_a uuid;
  v_sec_b uuid;

  v_fac1 uuid;
  v_fac1_uid uuid;
  v_fac2 uuid;
  v_fac2_uid uuid;

  v_stu1 uuid;
  v_stu1_uid uuid;
  v_stu2 uuid;
  v_stu2_uid uuid;
  v_stu3 uuid;
  v_stu3_uid uuid;

  v_sub1 uuid;
  v_sub2 uuid;
  v_sub3 uuid;
  v_sub4 uuid;

  v_room1 uuid;
  v_room2 uuid;
  v_lab1 uuid;

  v_slot1 uuid;
  v_slot2 uuid;
  v_slot3 uuid;
  v_slot4 uuid;
  v_slot5 uuid;

  v_ta1 uuid;
  v_ta2 uuid;
  v_unit1 uuid;
  v_unit2 uuid;

  v_gs_id uuid;
  v_cert_bonafide uuid;
  v_cert_merit uuid;

  v_exam_pub uuid;
  v_exam_pend uuid;
  v_es1 uuid;
  v_es2 uuid;
  v_es_omr uuid;
  v_res1 uuid;
  v_res2 uuid;
  v_res3 uuid;

  v_bank_id uuid;
  v_quiz_id uuid;
  v_qq1 uuid;
  v_qq2 uuid;
  v_omr_tpl_20 uuid;

  v_fee_struct_id uuid;
  v_fa1 uuid;
  v_fa2 uuid;
  v_fa3 uuid;

  v_asgn1 uuid;
  v_asgn2 uuid;

  v_hostel_b uuid;
  v_hostel_g uuid;
  v_hroom_b uuid;
  v_hroom_g uuid;

  v_route1 uuid;
  v_route2 uuid;
  v_book1 uuid;
  v_book2 uuid;
  v_club1 uuid;
  v_drive1 uuid;
  v_schol1 uuid;
  v_mg1 uuid;

  v_sess_id uuid;
  d_offset int;
BEGIN
  SELECT id INTO v_sa_uid FROM public.profiles WHERE role = 'super_admin' AND deleted_at IS NULL ORDER BY created_at LIMIT 1;
  SELECT id INTO v_admin_uid FROM public.profiles WHERE role = 'school_admin' AND deleted_at IS NULL ORDER BY created_at LIMIT 1;
  SELECT id INTO v_scse_id FROM public.schools WHERE code = 'scse' LIMIT 1;
  SELECT id INTO v_sece_id FROM public.schools WHERE code = 'sece' LIMIT 1;
  SELECT id INTO v_smgt_id FROM public.schools WHERE code = 'smgt' LIMIT 1;

  IF v_scse_id IS NULL THEN
    RETURN;
  END IF;

  -- Academic Year & Terms (College-wide shared)
  SELECT id INTO v_ay_id FROM public.academic_years WHERE is_current = true ORDER BY created_at LIMIT 1;
  IF v_ay_id IS NULL THEN
    INSERT INTO public.academic_years (school_id, name, start_date, end_date, is_current)
    VALUES (NULL, '2025-2026', '2025-07-01', '2026-05-31', true)
    RETURNING id INTO v_ay_id;
  END IF;

  SELECT id INTO v_term1_id FROM public.terms WHERE academic_year_id = v_ay_id AND term_number = 1 LIMIT 1;
  IF v_term1_id IS NULL THEN
    INSERT INTO public.terms (academic_year_id, school_id, name, term_number, start_date, end_date, is_current)
    VALUES (v_ay_id, NULL, 'Semester 1 (Odd)', 1, '2025-07-01', '2025-12-15', true)
    RETURNING id INTO v_term1_id;
  END IF;

  INSERT INTO public.terms (academic_year_id, school_id, name, term_number, start_date, end_date, is_current)
  VALUES (v_ay_id, NULL, 'Semester 2 (Even)', 2, '2026-01-05', '2026-05-31', false)
  ON CONFLICT (academic_year_id, term_number) DO NOTHING;
  SELECT id INTO v_term2_id FROM public.terms WHERE academic_year_id = v_ay_id AND term_number = 2 LIMIT 1;

  -- Departments & Clean Naming
  UPDATE public.departments
  SET name = 'Computer Science & Engineering'
  WHERE school_id = v_scse_id AND code = 'CSE' AND lower(trim(name)) = 'mpc';

  INSERT INTO public.departments (school_id, name, code)
  VALUES (v_scse_id, 'Computer Science & Engineering', 'CSE')
  ON CONFLICT (school_id, code) DO NOTHING;
  SELECT id INTO v_cse_dept FROM public.departments WHERE school_id = v_scse_id AND code = 'CSE' LIMIT 1;

  IF v_sece_id IS NOT NULL THEN
    INSERT INTO public.departments (school_id, name, code)
    VALUES (v_sece_id, 'Electronics & Communication', 'ECE')
    ON CONFLICT (school_id, code) DO NOTHING;
    SELECT id INTO v_ece_dept FROM public.departments WHERE school_id = v_sece_id AND code = 'ECE' LIMIT 1;

    INSERT INTO public.programs (department_id, school_id, name, code, duration_years, total_semesters)
    VALUES (v_ece_dept, v_sece_id, 'B.Tech ECE', 'ECE', 4, 8)
    ON CONFLICT (department_id, code) DO NOTHING;
    SELECT id INTO v_prog_ece FROM public.programs WHERE school_id = v_sece_id AND code = 'ECE' LIMIT 1;
  END IF;

  IF v_smgt_id IS NOT NULL THEN
    INSERT INTO public.departments (school_id, name, code)
    VALUES (v_smgt_id, 'Business & FinTech Analytics', 'MBA')
    ON CONFLICT (school_id, code) DO NOTHING;
    SELECT id INTO v_mgt_dept FROM public.departments WHERE school_id = v_smgt_id AND code = 'MBA' LIMIT 1;

    INSERT INTO public.programs (department_id, school_id, name, code, duration_years, total_semesters)
    VALUES (v_mgt_dept, v_smgt_id, 'MBA Digital Business', 'MBADB', 2, 4)
    ON CONFLICT (department_id, code) DO NOTHING;
  END IF;

  -- Faculty Lookup & HOD Assignment
  SELECT id, profile_id INTO v_fac1, v_fac1_uid FROM public.faculty WHERE school_id = v_scse_id AND employee_id = 'FAC001' LIMIT 1;
  SELECT id, profile_id INTO v_fac2, v_fac2_uid FROM public.faculty WHERE school_id = v_scse_id AND employee_id = 'EMP001' LIMIT 1;
  IF v_fac1 IS NULL THEN
    SELECT id, profile_id INTO v_fac1, v_fac1_uid FROM public.faculty WHERE school_id = v_scse_id ORDER BY created_at LIMIT 1;
  END IF;

  IF v_fac1 IS NOT NULL THEN
    UPDATE public.departments SET hod_faculty_id = v_fac1 WHERE id = v_cse_dept AND hod_faculty_id IS NULL;
    INSERT INTO public.faculty_permissions (
      faculty_id, school_id, can_manage_timetables, can_manage_attendance_exceptions,
      can_manage_exams, can_publish_results, can_approve_leave, is_hod, is_exam_controller
    )
    VALUES (v_fac1, v_scse_id, true, true, true, false, true, true, false)
    ON CONFLICT (faculty_id) DO NOTHING;
  END IF;

  -- SCSE Program, Classes, Sections
  INSERT INTO public.programs (department_id, school_id, name, code, duration_years, total_semesters)
  VALUES (v_cse_dept, v_scse_id, 'B.Tech CSE', 'CSE', 4, 8)
  ON CONFLICT (department_id, code) DO NOTHING;
  SELECT id INTO v_prog_cse FROM public.programs WHERE school_id = v_scse_id AND code = 'CSE' LIMIT 1;

  INSERT INTO public.classes (program_id, academic_year_id, school_id, name, year_number)
  VALUES (v_prog_cse, v_ay_id, v_scse_id, 'B.Tech CSE 3rd Year', 3)
  ON CONFLICT (program_id, academic_year_id, year_number) DO NOTHING;
  SELECT id INTO v_class_cse3 FROM public.classes WHERE school_id = v_scse_id AND program_id = v_prog_cse AND academic_year_id = v_ay_id LIMIT 1;

  INSERT INTO public.sections (class_id, school_id, name, capacity, class_teacher_faculty_id)
  VALUES (v_class_cse3, v_scse_id, 'Section A', 60, v_fac1)
  ON CONFLICT (class_id, name) DO NOTHING;
  INSERT INTO public.sections (class_id, school_id, name, capacity, class_teacher_faculty_id)
  VALUES (v_class_cse3, v_scse_id, 'Section B', 60, v_fac2)
  ON CONFLICT (class_id, name) DO NOTHING;
  SELECT id INTO v_sec_a FROM public.sections WHERE class_id = v_class_cse3 AND name = 'Section A' LIMIT 1;
  SELECT id INTO v_sec_b FROM public.sections WHERE class_id = v_class_cse3 AND name = 'Section B' LIMIT 1;

  -- Classrooms & Labs
  INSERT INTO public.rooms (school_id, name, building, floor, capacity)
  VALUES
    (v_scse_id, 'LH-301', 'Block A (SCSE)', 3, 70),
    (v_scse_id, 'LH-302', 'Block A (SCSE)', 3, 70),
    (v_scse_id, 'CS-Lab-1', 'Block B Labs', 2, 60)
  ON CONFLICT (school_id, name) DO NOTHING;
  SELECT id INTO v_room1 FROM public.rooms WHERE school_id = v_scse_id AND name = 'LH-301' LIMIT 1;
  SELECT id INTO v_room2 FROM public.rooms WHERE school_id = v_scse_id AND name = 'LH-302' LIMIT 1;
  SELECT id INTO v_lab1 FROM public.rooms WHERE school_id = v_scse_id AND name = 'CS-Lab-1' LIMIT 1;

  -- Subjects & Curriculum
  INSERT INTO public.subjects (school_id, department_id, name, code, type, credits, syllabus_summary)
  VALUES
    (v_scse_id, v_cse_dept, 'Database Management Systems', 'CS301', 'theory', 4, 'Relational model, SQL, normalization, transactions & indexing.'),
    (v_scse_id, v_cse_dept, 'Operating Systems', 'CS302', 'theory', 4, 'Processes, CPU scheduling, deadlocks, virtual memory & file systems.'),
    (v_scse_id, v_cse_dept, 'Computer Networks', 'CS303', 'theory', 3, 'TCP/IP stack, routing protocols, congestion control & DNS.'),
    (v_scse_id, v_cse_dept, 'Machine Learning Lab', 'CS304', 'lab', 2, 'Supervised learning, neural nets, evaluation metrics & deployment.')
  ON CONFLICT (school_id, code) DO NOTHING;

  SELECT id INTO v_sub1 FROM public.subjects WHERE school_id = v_scse_id AND code = 'CS301' LIMIT 1;
  SELECT id INTO v_sub2 FROM public.subjects WHERE school_id = v_scse_id AND code = 'CS302' LIMIT 1;
  SELECT id INTO v_sub3 FROM public.subjects WHERE school_id = v_scse_id AND code = 'CS303' LIMIT 1;
  SELECT id INTO v_sub4 FROM public.subjects WHERE school_id = v_scse_id AND code = 'CS304' LIMIT 1;

  INSERT INTO public.program_subjects (school_id, program_id, study_year, term_number, subject_id, is_elective)
  VALUES
    (v_scse_id, v_prog_cse, 3, 1, v_sub1, false),
    (v_scse_id, v_prog_cse, 3, 1, v_sub2, false),
    (v_scse_id, v_prog_cse, 3, 1, v_sub3, false),
    (v_scse_id, v_prog_cse, 3, 1, v_sub4, true)
  ON CONFLICT (school_id, program_id, study_year, term_number, subject_id) DO NOTHING;

  -- Syllabus Units
  INSERT INTO public.syllabus_units (school_id, subject_id, unit_number, title, topics_json, hours, learning_outcomes)
  VALUES
    (v_scse_id, v_sub1, 1, 'ER Modeling & Relational Algebra', '["ER Diagrams","Extended ER","Relational Algebra","Tuple Calculus"]'::jsonb, 10, 'Design normalized ER models.'),
    (v_scse_id, v_sub1, 2, 'SQL & Normalization (1NF-BCNF)', '["Joins & Subqueries","Views","Functional Dependencies","BCNF & 3NF"]'::jsonb, 12, 'Write complex queries and decompose schemas cleanly.'),
    (v_scse_id, v_sub1, 3, 'Transactions & Concurrency', '["ACID Properties","Two-Phase Locking","Deadlock Handling","WAL Recovery"]'::jsonb, 10, 'Ensure serializability and crash recovery.'),
    (v_scse_id, v_sub2, 1, 'Process Scheduling & Synchronization', '["PCB & Threads","SJF & Round Robin","Semaphores","Monitors"]'::jsonb, 12, 'Compare scheduling policies and fix race conditions.')
  ON CONFLICT (subject_id, unit_number) DO NOTHING;

  SELECT id INTO v_unit1 FROM public.syllabus_units WHERE subject_id = v_sub1 AND unit_number = 1 LIMIT 1;
  SELECT id INTO v_unit2 FROM public.syllabus_units WHERE subject_id = v_sub1 AND unit_number = 2 LIMIT 1;

  -- Students Lookup & Enrollments
  SELECT id, profile_id INTO v_stu1, v_stu1_uid FROM public.students WHERE pin_number = '21031A0599' LIMIT 1;
  SELECT id, profile_id INTO v_stu2, v_stu2_uid FROM public.students WHERE pin_number = '21031A0501' LIMIT 1;
  SELECT id, profile_id INTO v_stu3, v_stu3_uid FROM public.students WHERE pin_number = '21031A0502' LIMIT 1;

  IF v_stu1 IS NOT NULL THEN
    INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, school_id, roll_number, status)
    VALUES (v_stu1, v_sec_a, v_ay_id, v_scse_id, '21CSE099', 'active')
    ON CONFLICT (student_id, academic_year_id) DO NOTHING;
  END IF;
  IF v_stu2 IS NOT NULL THEN
    INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, school_id, roll_number, status)
    VALUES (v_stu2, v_sec_a, v_ay_id, v_scse_id, '21CSE001', 'active')
    ON CONFLICT (student_id, academic_year_id) DO NOTHING;
  END IF;
  IF v_stu3 IS NOT NULL THEN
    INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, school_id, roll_number, status)
    VALUES (v_stu3, v_sec_a, v_ay_id, v_scse_id, '21CSE002', 'active')
    ON CONFLICT (student_id, academic_year_id) DO NOTHING;
  END IF;

  -- Teaching Assignments
  IF v_fac1 IS NOT NULL THEN
    INSERT INTO public.teaching_assignments (faculty_id, subject_id, section_id, term_id, school_id)
    VALUES (v_fac1, v_sub1, v_sec_a, v_term1_id, v_scse_id)
    ON CONFLICT (subject_id, section_id, term_id) DO NOTHING;
    SELECT id INTO v_ta1 FROM public.teaching_assignments WHERE subject_id = v_sub1 AND section_id = v_sec_a AND term_id = v_term1_id LIMIT 1;

    INSERT INTO public.teaching_assignments (faculty_id, subject_id, section_id, term_id, school_id)
    VALUES (v_fac1, v_sub4, v_sec_a, v_term1_id, v_scse_id)
    ON CONFLICT (subject_id, section_id, term_id) DO NOTHING;
  END IF;

  IF v_fac2 IS NOT NULL THEN
    INSERT INTO public.teaching_assignments (faculty_id, subject_id, section_id, term_id, school_id)
    VALUES (v_fac2, v_sub2, v_sec_a, v_term1_id, v_scse_id)
    ON CONFLICT (subject_id, section_id, term_id) DO NOTHING;
    SELECT id INTO v_ta2 FROM public.teaching_assignments WHERE subject_id = v_sub2 AND section_id = v_sec_a AND term_id = v_term1_id LIMIT 1;

    INSERT INTO public.teaching_assignments (faculty_id, subject_id, section_id, term_id, school_id)
    VALUES (v_fac2, v_sub3, v_sec_a, v_term1_id, v_scse_id)
    ON CONFLICT (subject_id, section_id, term_id) DO NOTHING;
  END IF;

  IF v_ta1 IS NOT NULL AND v_unit1 IS NOT NULL THEN
    INSERT INTO public.syllabus_progress (school_id, teaching_assignment_id, syllabus_unit_id, status, completed_hours, last_covered_topic, updated_by)
    VALUES (v_scse_id, v_ta1, v_unit1, 'completed', 10, 'Relational Algebra Division Operator', v_fac1_uid)
    ON CONFLICT (teaching_assignment_id, syllabus_unit_id) DO NOTHING;
  END IF;
  IF v_ta1 IS NOT NULL AND v_unit2 IS NOT NULL THEN
    INSERT INTO public.syllabus_progress (school_id, teaching_assignment_id, syllabus_unit_id, status, completed_hours, last_covered_topic, updated_by)
    VALUES (v_scse_id, v_ta1, v_unit2, 'in_progress', 6, 'Boyce-Codd Normal Form Examples', v_fac1_uid)
    ON CONFLICT (teaching_assignment_id, syllabus_unit_id) DO NOTHING;
  END IF;

  -- College-wide Standards (Grading, Holidays, Cert Templates, Announcements)
  SELECT id INTO v_gs_id FROM public.grading_schemes WHERE school_id IS NULL LIMIT 1;
  IF v_gs_id IS NULL THEN
    INSERT INTO public.grading_schemes (school_id, name, rules_json, is_default)
    VALUES (
      NULL,
      'GGU 10-Point Academic Scale',
      '[{"grade":"O","min":90,"max":100,"points":10},{"grade":"A+","min":80,"max":89,"points":9},{"grade":"A","min":70,"max":79,"points":8},{"grade":"B+","min":60,"max":69,"points":7},{"grade":"B","min":50,"max":59,"points":6},{"grade":"C","min":40,"max":49,"points":5},{"grade":"F","min":0,"max":39,"points":0}]'::jsonb,
      true
    )
    RETURNING id INTO v_gs_id;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.holidays WHERE school_id IS NULL) THEN
    INSERT INTO public.holidays (school_id, holiday_date, title, holiday_type)
    VALUES
      (NULL, CURRENT_DATE + 12, 'University Foundation Day', 'college'),
      (NULL, CURRENT_DATE + 28, 'Mid-Semester Preparation Break', 'exam_prep'),
      (NULL, '2026-08-15', 'Independence Day', 'public'),
      (NULL, '2026-10-02', 'Gandhi Jayanti', 'public');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.certificate_templates WHERE school_id IS NULL) THEN
    INSERT INTO public.certificate_templates (school_id, name, template_type, template_html, is_active)
    VALUES
      (NULL, 'Official Bonafide Certificate', 'bonafide', '<h2>{{institution_name}}</h2><p>This certifies that {{student_name}} (PIN: {{pin_number}}) is a bonafide full-time student of {{school_name}}.</p>', true),
      (NULL, 'Academic Merit Award', 'merit', '<h2>{{institution_name}}</h2><p>Awarded to {{student_name}} (PIN: {{pin_number}}) for Academic Excellence.</p>', true),
      (NULL, 'Transfer Certificate (TC)', 'transfer', '<h2>{{institution_name}}</h2><p>Official Transfer Certificate issued to {{student_name}} ({{pin_number}}).</p>', true);
  END IF;
  SELECT id INTO v_cert_bonafide FROM public.certificate_templates WHERE school_id IS NULL AND template_type = 'bonafide' LIMIT 1;
  SELECT id INTO v_cert_merit FROM public.certificate_templates WHERE school_id IS NULL AND template_type = 'merit' LIMIT 1;

  IF v_sa_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.announcements WHERE school_id IS NULL) THEN
    INSERT INTO public.announcements (school_id, title, body, target_scope, priority, published_by)
    VALUES
      (NULL, 'GGU Semester Academic Calendar & 75% Attendance Policy', 'All schools are reminded to maintain 75% minimum attendance before End-Semester examinations. Defaulter alerts trigger automatically.', 'all', 'urgent', v_sa_uid),
      (NULL, 'Campus Placement & Internship Readiness Drive 2026', 'Pre-final and final year students across SCSE, SECE and SMGT can view company drives and apply directly inside Placement Cell.', 'students', 'normal', v_sa_uid);
  END IF;

  IF v_admin_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.announcements WHERE school_id = v_scse_id) THEN
    INSERT INTO public.announcements (school_id, title, body, target_scope, priority, published_by)
    VALUES
      (v_scse_id, 'SCSE Coding Hackathon Registration Closing Soon', 'Register 3-member teams under Clubs & Events before Friday 5 PM for Catalyst Hackathon 2026.', 'students', 'normal', v_admin_uid),
      (v_scse_id, 'Faculty Marks Entry Window Notice', 'All SCSE faculty teaching Odd Semester subjects are requested to finalize Mid-Semester marks and OMR sheets.', 'faculty', 'urgent', v_admin_uid);
  END IF;

  -- Timetable Slots & Weekly Schedule
  INSERT INTO public.timetable_slots (school_id, name, start_time, end_time, slot_order)
  VALUES
    (v_scse_id, 'Period 1', '09:00', '09:50', 1),
    (v_scse_id, 'Period 2', '10:00', '10:50', 2),
    (v_scse_id, 'Period 3', '11:00', '11:50', 3),
    (v_scse_id, 'Period 4', '12:00', '12:50', 4),
    (v_scse_id, 'Period 5', '14:00', '14:50', 5)
  ON CONFLICT (school_id, slot_order) DO NOTHING;

  SELECT id INTO v_slot1 FROM public.timetable_slots WHERE school_id = v_scse_id AND slot_order = 1 LIMIT 1;
  SELECT id INTO v_slot2 FROM public.timetable_slots WHERE school_id = v_scse_id AND slot_order = 2 LIMIT 1;
  SELECT id INTO v_slot3 FROM public.timetable_slots WHERE school_id = v_scse_id AND slot_order = 3 LIMIT 1;
  SELECT id INTO v_slot4 FROM public.timetable_slots WHERE school_id = v_scse_id AND slot_order = 4 LIMIT 1;
  SELECT id INTO v_slot5 FROM public.timetable_slots WHERE school_id = v_scse_id AND slot_order = 5 LIMIT 1;

  IF v_fac1 IS NOT NULL AND v_fac2 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.timetables WHERE school_id = v_scse_id) THEN
    FOR d_offset IN 1..5 LOOP
      INSERT INTO public.timetables (school_id, term_id, section_id, subject_id, faculty_id, room_id, slot_id, day_of_week, is_active)
      VALUES
        (v_scse_id, v_term1_id, v_sec_a, v_sub1, v_fac1, v_room1, v_slot1, d_offset, true),
        (v_scse_id, v_term1_id, v_sec_a, v_sub2, v_fac2, v_room1, v_slot2, d_offset, true),
        (v_scse_id, v_term1_id, v_sec_a, v_sub3, v_fac2, v_room2, v_slot3, d_offset, true),
        (v_scse_id, v_term1_id, v_sec_a, v_sub4, v_fac1, v_lab1, v_slot4, d_offset, true)
      ON CONFLICT DO NOTHING;
    END LOOP;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.academic_calendar_events WHERE school_id = v_scse_id) THEN
    INSERT INTO public.academic_calendar_events (school_id, term_id, title, description, start_at, end_at, event_type, created_by)
    VALUES
      (v_scse_id, v_term1_id, 'SCSE Project Review I', 'Mid-semester mini-project architecture review for 3rd year sections.', now() + interval '4 days', now() + interval '5 days', 'event', v_admin_uid),
      (v_scse_id, v_term1_id, 'Assignment II Submission Cutoff', 'DBMS SQL normalization assignment deadline.', now() + interval '7 days', now() + interval '7 days', 'deadline', v_admin_uid),
      (v_scse_id, v_term1_id, 'Internal Exam Week', 'Mid-Semester assessment cycle across CSE.', now() + interval '14 days', now() + interval '19 days', 'exam_period', v_admin_uid);
  END IF;

  -- Attendance Sessions, Records & Summary (so analytics + shortage warnings work live)
  IF v_fac1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.attendance_sessions WHERE school_id = v_scse_id) THEN
    INSERT INTO public.attendance_sessions (school_id, section_id, subject_id, faculty_id, session_date, start_time, end_time, topic_covered, is_finalized)
    VALUES (v_scse_id, v_sec_a, v_sub1, v_fac1, CURRENT_DATE - 2, '09:00', '09:50', 'BCNF Normalization & Decomposition', true)
    RETURNING id INTO v_sess_id;

    IF v_stu1 IS NOT NULL THEN
      INSERT INTO public.attendance_records (session_id, student_id, school_id, status, marked_by)
      VALUES (v_sess_id, v_stu1, v_scse_id, 'present', COALESCE(v_fac1_uid, v_admin_uid))
      ON CONFLICT (session_id, student_id) DO NOTHING;
    END IF;
    IF v_stu2 IS NOT NULL THEN
      INSERT INTO public.attendance_records (session_id, student_id, school_id, status, marked_by)
      VALUES (v_sess_id, v_stu2, v_scse_id, 'present', COALESCE(v_fac1_uid, v_admin_uid))
      ON CONFLICT (session_id, student_id) DO NOTHING;
    END IF;
    IF v_stu3 IS NOT NULL THEN
      INSERT INTO public.attendance_records (session_id, student_id, school_id, status, marked_by)
      VALUES (v_sess_id, v_stu3, v_scse_id, 'absent', COALESCE(v_fac1_uid, v_admin_uid))
      ON CONFLICT (session_id, student_id) DO NOTHING;
    END IF;
  END IF;

  IF v_stu1 IS NOT NULL THEN
    INSERT INTO public.attendance_summary (school_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    VALUES
      (v_scse_id, v_stu1, v_sub1, 16, 13, 1, 0, 87.5),
      (v_scse_id, v_stu1, v_sub2, 14, 12, 0, 1, 92.9)
    ON CONFLICT (student_id, subject_id) DO NOTHING;
  END IF;
  IF v_stu2 IS NOT NULL THEN
    INSERT INTO public.attendance_summary (school_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    VALUES
      (v_scse_id, v_stu2, v_sub1, 16, 15, 0, 1, 100.0),
      (v_scse_id, v_stu2, v_sub2, 14, 13, 0, 0, 92.9)
    ON CONFLICT (student_id, subject_id) DO NOTHING;
  END IF;
  IF v_stu3 IS NOT NULL THEN
    INSERT INTO public.attendance_summary (school_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    VALUES
      (v_scse_id, v_stu3, v_sub1, 16, 9, 1, 0, 62.5),
      (v_scse_id, v_stu3, v_sub2, 14, 10, 0, 0, 71.4)
    ON CONFLICT (student_id, subject_id) DO NOTHING;
  END IF;

  -- Attendance Correction & Leave Requests
  IF v_fac1_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.attendance_corrections WHERE school_id = v_scse_id) THEN
    PERFORM 1;
    INSERT INTO public.attendance_corrections (school_id, record_id, requested_by, old_status, new_status, reason, status)
    SELECT v_scse_id, ar.id, v_fac1_uid, 'absent', 'excused', 'Student represented GGU at state inter-university coding hackathon.', 'pending'
    FROM public.attendance_records ar WHERE ar.school_id = v_scse_id LIMIT 1;
  END IF;

  IF v_stu1_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.leave_requests WHERE school_id = v_scse_id) THEN
    INSERT INTO public.leave_requests (school_id, applicant_id, applicant_role, leave_type, start_date, end_date, reason, status, reviewed_by, review_remarks)
    VALUES
      (v_scse_id, v_stu1_uid, 'student', 'duty', CURRENT_DATE - 5, CURRENT_DATE - 4, 'National Smart India Hackathon Finals', 'approved', v_fac1_uid, 'Duty leave approved on OD certificate'),
      (v_scse_id, COALESCE(v_stu3_uid, v_stu1_uid), 'student', 'sick', CURRENT_DATE + 1, CURRENT_DATE + 2, 'Seasonal viral fever recovery rest', 'pending', NULL, NULL);

    IF v_fac2_uid IS NOT NULL THEN
      INSERT INTO public.leave_requests (school_id, applicant_id, applicant_role, leave_type, start_date, end_date, reason, status, reviewed_by, review_remarks)
      VALUES (v_scse_id, v_fac2_uid, 'faculty', 'casual', CURRENT_DATE + 4, CURRENT_DATE + 4, 'Keynote talk at IEEE Symposium', 'approved', v_admin_uid, 'Alternate faculty arranged');
    END IF;
  END IF;

  -- Exams, Marks, Results, Revaluations, Seating, Invigilation
  SELECT id INTO v_exam_pub FROM public.exams WHERE school_id = v_scse_id AND is_published = true LIMIT 1;
  IF v_exam_pub IS NULL THEN
    INSERT INTO public.exams (school_id, academic_year_id, term_id, grading_scheme_id, name, exam_type, start_date, end_date, is_published, published_at, class_id, status, created_by)
    VALUES
      (v_scse_id, v_ay_id, v_term1_id, v_gs_id, 'Mid-Semester Examination I', 'internal', CURRENT_DATE - 20, CURRENT_DATE - 15, true, now() - interval '10 days', v_class_cse3, 'published', v_admin_uid)
    RETURNING id INTO v_exam_pub;
  END IF;

  SELECT id INTO v_exam_pend FROM public.exams WHERE school_id = v_scse_id AND status = 'pending_super_admin' LIMIT 1;
  IF v_exam_pend IS NULL THEN
    INSERT INTO public.exams (school_id, academic_year_id, term_id, grading_scheme_id, name, exam_type, start_date, end_date, is_published, class_id, status, created_by)
    VALUES
      (v_scse_id, v_ay_id, v_term1_id, v_gs_id, 'Unit Test II (OMR Evaluation)', 'omr', CURRENT_DATE + 3, CURRENT_DATE + 5, false, v_class_cse3, 'pending_super_admin', v_admin_uid)
    RETURNING id INTO v_exam_pend;
  END IF;

  IF v_exam_pub IS NOT NULL THEN
    INSERT INTO public.exam_subjects (exam_id, subject_id, section_id, school_id, exam_date, max_marks, pass_marks)
    VALUES
      (v_exam_pub, v_sub1, v_sec_a, v_scse_id, CURRENT_DATE - 20, 100, 40),
      (v_exam_pub, v_sub2, v_sec_a, v_scse_id, CURRENT_DATE - 18, 100, 40)
    ON CONFLICT (exam_id, subject_id, section_id) DO NOTHING;

    SELECT id INTO v_es1 FROM public.exam_subjects WHERE exam_id = v_exam_pub AND subject_id = v_sub1 LIMIT 1;
    SELECT id INTO v_es2 FROM public.exam_subjects WHERE exam_id = v_exam_pub AND subject_id = v_sub2 LIMIT 1;

    IF v_es1 IS NOT NULL AND v_stu1 IS NOT NULL THEN
      INSERT INTO public.exam_marks (exam_subject_id, student_id, school_id, marks_obtained, is_absent, grade, grade_points, entered_by, status, source)
      VALUES
        (v_es1, v_stu1, v_scse_id, 91, false, 'O', 10, COALESCE(v_fac1_uid, v_admin_uid), 'published', 'manual'),
        (v_es2, v_stu1, v_scse_id, 86, false, 'A+', 9, COALESCE(v_fac2_uid, v_admin_uid), 'published', 'manual')
      ON CONFLICT (exam_subject_id, student_id) DO NOTHING;

      INSERT INTO public.results (school_id, exam_id, term_id, student_id, version, total_marks, max_total, percentage, grade, sgpa, cgpa, rank_in_class, verdict)
      VALUES (v_scse_id, v_exam_pub, v_term1_id, v_stu1, 1, 177, 200, 88.5, 'A+', 9.5, 9.3, 2, 'pass')
      ON CONFLICT (exam_id, student_id, version) DO NOTHING;
      SELECT id INTO v_res1 FROM public.results WHERE exam_id = v_exam_pub AND student_id = v_stu1 LIMIT 1;
      IF v_res1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.result_subjects WHERE result_id = v_res1) THEN
        INSERT INTO public.result_subjects (school_id, result_id, exam_subject_id, subject_id, marks_obtained, max_marks, pass_marks, grade, grade_points, passed)
        VALUES
          (v_scse_id, v_res1, v_es1, v_sub1, 91, 100, 40, 'O', 10, true),
          (v_scse_id, v_res1, v_es2, v_sub2, 86, 100, 40, 'A+', 9, true);
      END IF;
    END IF;

    IF v_es1 IS NOT NULL AND v_stu2 IS NOT NULL THEN
      INSERT INTO public.exam_marks (exam_subject_id, student_id, school_id, marks_obtained, is_absent, grade, grade_points, entered_by, status, source)
      VALUES
        (v_es1, v_stu2, v_scse_id, 95, false, 'O', 10, COALESCE(v_fac1_uid, v_admin_uid), 'published', 'manual'),
        (v_es2, v_stu2, v_scse_id, 92, false, 'O', 10, COALESCE(v_fac2_uid, v_admin_uid), 'published', 'manual')
      ON CONFLICT (exam_subject_id, student_id) DO NOTHING;

      INSERT INTO public.results (school_id, exam_id, term_id, student_id, version, total_marks, max_total, percentage, grade, sgpa, cgpa, rank_in_class, verdict)
      VALUES (v_scse_id, v_exam_pub, v_term1_id, v_stu2, 1, 187, 200, 93.5, 'O', 10.0, 9.8, 1, 'pass')
      ON CONFLICT (exam_id, student_id, version) DO NOTHING;
    END IF;

    IF v_es1 IS NOT NULL AND v_stu3 IS NOT NULL THEN
      INSERT INTO public.exam_marks (exam_subject_id, student_id, school_id, marks_obtained, is_absent, grade, grade_points, entered_by, status, source)
      VALUES
        (v_es1, v_stu3, v_scse_id, 72, false, 'A', 8, COALESCE(v_fac1_uid, v_admin_uid), 'published', 'manual'),
        (v_es2, v_stu3, v_scse_id, 68, false, 'B+', 7, COALESCE(v_fac2_uid, v_admin_uid), 'published', 'manual')
      ON CONFLICT (exam_subject_id, student_id) DO NOTHING;

      INSERT INTO public.results (school_id, exam_id, term_id, student_id, version, total_marks, max_total, percentage, grade, sgpa, cgpa, rank_in_class, verdict)
      VALUES (v_scse_id, v_exam_pub, v_term1_id, v_stu3, 1, 140, 200, 70.0, 'A', 7.5, 7.6, 3, 'pass')
      ON CONFLICT (exam_id, student_id, version) DO NOTHING;

      IF NOT EXISTS (SELECT 1 FROM public.revaluation_requests WHERE school_id = v_scse_id) THEN
        INSERT INTO public.revaluation_requests (school_id, exam_subject_id, student_id, reason, status, old_marks)
        VALUES (v_scse_id, v_es2, v_stu3, 'Requesting recount of Section B 10-mark SQL normalization solution.', 'pending', 68);
      END IF;
    END IF;
  END IF;

  IF v_exam_pend IS NOT NULL THEN
    INSERT INTO public.exam_subjects (exam_id, subject_id, section_id, school_id, exam_date, max_marks, pass_marks)
    VALUES (v_exam_pend, v_sub1, v_sec_a, v_scse_id, CURRENT_DATE + 3, 20, 8)
    ON CONFLICT (exam_id, subject_id, section_id) DO NOTHING;
    SELECT id INTO v_es_omr FROM public.exam_subjects WHERE exam_id = v_exam_pend AND subject_id = v_sub1 LIMIT 1;

    IF v_stu1 IS NOT NULL THEN
      INSERT INTO public.hall_tickets (school_id, exam_id, student_id, ticket_no)
      VALUES (v_scse_id, v_exam_pend, v_stu1, 'HT-GGU-2026-0599')
      ON CONFLICT (school_id, exam_id, student_id) DO NOTHING;
    END IF;
    IF v_es_omr IS NOT NULL AND v_room1 IS NOT NULL AND v_stu1 IS NOT NULL THEN
      INSERT INTO public.exam_seating_allocations (school_id, exam_subject_id, room_id, student_id, seat_number, bench_code)
      VALUES (v_scse_id, v_es_omr, v_room1, v_stu1, 'A-12', 'Row 3 • Desk 2')
      ON CONFLICT (exam_subject_id, student_id) DO NOTHING;
      IF v_fac1 IS NOT NULL THEN
        INSERT INTO public.invigilation_duties (school_id, exam_subject_id, room_id, faculty_id, duty_role, status)
        VALUES (v_scse_id, v_es_omr, v_room1, v_fac1, 'invigilator', 'assigned')
        ON CONFLICT (exam_subject_id, room_id, faculty_id) DO NOTHING;
      END IF;

      SELECT id INTO v_omr_tpl_20 FROM public.omr_templates WHERE question_count = 20 ORDER BY created_at LIMIT 1;
      IF v_omr_tpl_20 IS NOT NULL THEN
        INSERT INTO public.omr_exams (school_id, exam_subject_id, template_id, answer_keys_json, marking_scheme_json, status, created_by)
        VALUES (
          v_scse_id, v_es_omr, v_omr_tpl_20,
          '{"A":["A","B","C","D","A","B","C","D","A","B","C","D","A","B","C","D","A","B","C","D"]}'::jsonb,
          '{"correct":1,"incorrect":0,"multi_mark":"zero"}'::jsonb,
          'active', COALESCE(v_fac1_uid, v_admin_uid)
        )
        ON CONFLICT (exam_subject_id) DO NOTHING;
      END IF;
    END IF;
  END IF;

  -- Question Banks, Questions, Question Papers, Model Papers, Quizzes
  IF COALESCE(v_fac1_uid, v_admin_uid) IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.question_banks WHERE school_id = v_scse_id) THEN
    INSERT INTO public.question_banks (school_id, subject_id, title, visibility, created_by)
    VALUES (v_scse_id, v_sub1, 'DBMS Core Question Bank (2026)', 'department', COALESCE(v_fac1_uid, v_admin_uid))
    RETURNING id INTO v_bank_id;

    INSERT INTO public.questions (school_id, bank_id, question_type, question_text, options_json, correct_answer_json, explanation, marks, difficulty, topic, unit_id, created_by)
    VALUES
      (v_scse_id, v_bank_id, 'mcq', 'Which normal form eliminates all transitive dependencies on a candidate key?', '["1NF","2NF","3NF","4NF"]'::jsonb, '{"index":2}'::jsonb, 'Third Normal Form removes non-prime attribute transitive dependencies.', 2, 'easy', 'Normalization', v_unit2, v_fac1_uid),
      (v_scse_id, v_bank_id, 'mcq', 'Which ACID property guarantees that committed changes survive power failures?', '["Atomicity","Consistency","Isolation","Durability"]'::jsonb, '{"index":3}'::jsonb, 'Durability ensures committed transactions persist via WAL logs.', 2, 'medium', 'Transactions', v_unit1, v_fac1_uid);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.quizzes WHERE school_id = v_scse_id) AND COALESCE(v_fac1_uid, v_admin_uid) IS NOT NULL THEN
    INSERT INTO public.quizzes (school_id, class_id, section_id, subject_id, title, duration_minutes, max_attempts, shuffle_questions, result_mode, pass_percent, starts_at, ends_at, is_published, created_by)
    VALUES (v_scse_id, v_class_cse3, v_sec_a, v_sub1, 'DBMS SQL & Normalization Quick Sprint', 15, 2, false, 'instant', 50, now() - interval '1 day', now() + interval '14 days', true, COALESCE(v_fac1_uid, v_admin_uid))
    RETURNING id INTO v_quiz_id;

    INSERT INTO public.quiz_questions (school_id, quiz_id, question_snapshot_json, order_index, marks)
    VALUES
      (v_scse_id, v_quiz_id, '{"question_text":"Which SQL clause filters aggregated groups?","question_type":"mcq","options":["WHERE","HAVING","GROUP BY","ORDER BY"],"correct_answer":{"index":1},"marks":2}'::jsonb, 1, 2),
      (v_scse_id, v_quiz_id, '{"question_text":"Which key uniquely identifies a tuple in a relation?","question_type":"mcq","options":["Foreign Key","Primary Key","Check Key","Duplicate Key"],"correct_answer":{"index":1},"marks":2}'::jsonb, 2, 2);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.model_papers WHERE school_id = v_scse_id) AND COALESCE(v_fac1_uid, v_admin_uid) IS NOT NULL THEN
    INSERT INTO public.model_papers (school_id, class_id, subject_id, academic_year, title, file_path, visibility, uploaded_by, download_count)
    VALUES
      (v_scse_id, v_class_cse3, v_sub1, '2025-2026', 'CS301 DBMS Previous Year End-Sem Model Paper', 'scse/model-papers/cs301-2025-model.pdf', 'students', COALESCE(v_fac1_uid, v_admin_uid), 24),
      (v_scse_id, v_class_cse3, v_sub2, '2025-2026', 'CS302 Operating Systems Solved Question Bank', 'scse/model-papers/cs302-solved.pdf', 'students', COALESCE(v_fac2_uid, v_admin_uid), 19);
  END IF;

  -- Fees, Allocations & Receipts
  INSERT INTO public.fee_structures (school_id, academic_year_id, program_id, name, total_amount, due_date, breakdown_json)
  VALUES (v_scse_id, v_ay_id, v_prog_cse, 'B.Tech CSE Odd Semester Tuition & Lab', 48500, CURRENT_DATE + 15, '{"Tuition Fee":40000,"Computer Lab & Cloud":5500,"Exam & Library Fee":3000}'::jsonb)
  ON CONFLICT (school_id, academic_year_id, program_id, name) DO NOTHING;
  SELECT id INTO v_fee_struct_id FROM public.fee_structures WHERE school_id = v_scse_id AND academic_year_id = v_ay_id LIMIT 1;

  IF v_fee_struct_id IS NOT NULL THEN
    IF v_stu1 IS NOT NULL THEN
      INSERT INTO public.fee_allocations (fee_structure_id, student_id, school_id, assigned_amount, discount_amount, paid_amount, status)
      VALUES (v_fee_struct_id, v_stu1, v_scse_id, 48500, 5000, 25000, 'partial')
      ON CONFLICT (fee_structure_id, student_id) DO NOTHING;
      SELECT id INTO v_fa1 FROM public.fee_allocations WHERE fee_structure_id = v_fee_struct_id AND student_id = v_stu1 LIMIT 1;
      IF v_fa1 IS NOT NULL AND v_admin_uid IS NOT NULL THEN
        INSERT INTO public.fee_payments (fee_allocation_id, school_id, receipt_number, amount_paid, payment_mode, transaction_ref, payment_date, collected_by, remarks)
        VALUES (v_fa1, v_scse_id, 'GGU-SCSE-2026-001', 25000, 'upi', 'UPI-4092817263', CURRENT_DATE - 10, v_admin_uid, 'First installment with merit scholarship discount')
        ON CONFLICT (school_id, receipt_number) DO NOTHING;
      END IF;
    END IF;
    IF v_stu2 IS NOT NULL THEN
      INSERT INTO public.fee_allocations (fee_structure_id, student_id, school_id, assigned_amount, discount_amount, paid_amount, status)
      VALUES (v_fee_struct_id, v_stu2, v_scse_id, 48500, 0, 48500, 'paid')
      ON CONFLICT (fee_structure_id, student_id) DO NOTHING;
    END IF;
    IF v_stu3 IS NOT NULL THEN
      INSERT INTO public.fee_allocations (fee_structure_id, student_id, school_id, assigned_amount, discount_amount, paid_amount, status)
      VALUES (v_fee_struct_id, v_stu3, v_scse_id, 48500, 0, 0, 'unpaid')
      ON CONFLICT (fee_structure_id, student_id) DO NOTHING;
    END IF;
  END IF;

  -- Issued Certificates (QR verifiable)
  IF v_cert_bonafide IS NOT NULL AND v_admin_uid IS NOT NULL AND v_stu1 IS NOT NULL THEN
    INSERT INTO public.issued_certificates (template_id, student_id, school_id, certificate_number, verification_token, issue_date, issued_by)
    VALUES (v_cert_bonafide, v_stu1, v_scse_id, 'GGU-BON-2026-0099', 'verify-ggu-bon-2026-0099', CURRENT_DATE - 3, v_admin_uid)
    ON CONFLICT (school_id, certificate_number) DO NOTHING;
  END IF;
  IF v_cert_merit IS NOT NULL AND v_admin_uid IS NOT NULL AND v_stu2 IS NOT NULL THEN
    INSERT INTO public.issued_certificates (template_id, student_id, school_id, certificate_number, verification_token, issue_date, issued_by)
    VALUES (v_cert_merit, v_stu2, v_scse_id, 'GGU-MRT-2026-0001', 'verify-ggu-mrt-2026-0001', CURRENT_DATE - 1, v_admin_uid)
    ON CONFLICT (school_id, certificate_number) DO NOTHING;
  END IF;

  -- Online Admissions & Cross-School Requests
  INSERT INTO public.admission_applications (school_id, program_id, academic_year_id, application_no, applicant_name, email, phone, guardian_name, previous_institution, qualifying_exam_pct, entrance_score, status)
  VALUES
    (v_scse_id, v_prog_cse, v_ay_id, 'APP-2026-101', 'Rohan Varma', 'rohan.varma@example.in', '+91 9848011223', 'Suresh Varma', 'Narayana Jr College', 94.2, 92, 'shortlisted'),
    (v_scse_id, v_prog_cse, v_ay_id, 'APP-2026-102', 'Meera Nair', 'meera.nair@example.in', '+91 9848044556', 'Rajesh Nair', 'Sri Chaitanya Academy', 96.5, 95, 'submitted')
  ON CONFLICT (school_id, application_no) DO NOTHING;

  IF v_sece_id IS NOT NULL AND v_sa_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.cross_school_requests) THEN
    IF v_stu3 IS NOT NULL THEN
      INSERT INTO public.cross_school_requests (request_type, source_school_id, target_school_id, student_id, reason, status, requested_by)
      VALUES ('student_transfer', v_scse_id, v_sece_id, v_stu3, 'Requesting inter-school branch change to Electronics & Embedded Systems.', 'pending', COALESCE(v_admin_uid, v_sa_uid));
    END IF;
    IF v_fac2 IS NOT NULL THEN
      INSERT INTO public.cross_school_requests (request_type, source_school_id, target_school_id, faculty_id, reason, status, requested_by)
      VALUES ('visiting_faculty', v_scse_id, v_sece_id, v_fac2, 'Visiting seminar course in Operating Systems for Embedded Processors.', 'source_approved', COALESCE(v_admin_uid, v_sa_uid));
    END IF;
  END IF;

  -- LMS Assignments, Study Materials, Course Registrations & Mentors
  IF NOT EXISTS (SELECT 1 FROM public.assignments WHERE school_id = v_scse_id) THEN
    INSERT INTO public.assignments (school_id, subject_id, section_id, faculty_id, created_by, title, instructions, due_at, max_marks, is_published)
    VALUES
      (v_scse_id, v_sub1, v_sec_a, v_fac1, v_fac1_uid, 'ER Diagram & SQL Normalization Lab', 'Submit relational schema SQL script and BCNF normalization proof PDF.', now() + interval '5 days', 25, true)
    RETURNING id INTO v_asgn1;

    INSERT INTO public.assignments (school_id, subject_id, section_id, faculty_id, created_by, title, instructions, due_at, max_marks, is_published)
    VALUES
      (v_scse_id, v_sub2, v_sec_a, v_fac2, v_fac2_uid, 'CPU Scheduling Simulator (RR vs SJF)', 'Implement Round-Robin & Shortest-Job-First turnaround calculator.', now() + interval '9 days', 30, true)
    RETURNING id INTO v_asgn2;

    IF v_stu1 IS NOT NULL AND v_asgn1 IS NOT NULL THEN
      INSERT INTO public.assignment_submissions (school_id, assignment_id, student_id, submission_text, marks_awarded, feedback, graded_by, graded_at, status)
      VALUES (v_scse_id, v_asgn1, v_stu1, 'Uploaded normalized schema SQL with foreign key indexes and test queries.', 23, 'Clean BCNF decomposition and concise indexing notes.', v_fac1_uid, now(), 'graded')
      ON CONFLICT (assignment_id, student_id) DO NOTHING;
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.study_materials WHERE school_id = v_scse_id) THEN
    INSERT INTO public.study_materials (school_id, subject_id, section_id, uploaded_by, title, description, material_type, unit_no)
    VALUES
      (v_scse_id, v_sub1, v_sec_a, v_fac1_uid, 'Unit 1 & 2 — Relational Algebra & BCNF Deck', 'Complete lecture slides with solved normalization problems.', 'slides', 2),
      (v_scse_id, v_sub2, v_sec_a, v_fac2_uid, 'Linux Kernel Process & Thread Lab Manual', 'Step-by-step pthreads synchronization examples.', 'lab_manual', 1);
  END IF;

  IF v_stu1 IS NOT NULL THEN
    INSERT INTO public.course_registrations (school_id, student_id, term_id, subject_id, registration_type, status, approved_by)
    VALUES
      (v_scse_id, v_stu1, v_term1_id, v_sub1, 'core', 'approved', v_admin_uid),
      (v_scse_id, v_stu1, v_term1_id, v_sub4, 'elective', 'approved', v_admin_uid)
    ON CONFLICT (student_id, term_id, subject_id) DO NOTHING;
  END IF;

  IF v_fac1 IS NOT NULL AND v_stu1 IS NOT NULL THEN
    INSERT INTO public.mentor_groups (school_id, faculty_id, student_id, academic_year_id, notes)
    VALUES (v_scse_id, v_fac1, v_stu1, v_ay_id, 'Strong technical foundation; preparing for GATE & cloud internships.')
    ON CONFLICT (school_id, faculty_id, student_id) DO NOTHING;
    SELECT id INTO v_mg1 FROM public.mentor_groups WHERE school_id = v_scse_id AND faculty_id = v_fac1 AND student_id = v_stu1 LIMIT 1;
    IF v_mg1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.mentor_meetings WHERE mentor_group_id = v_mg1) THEN
      INSERT INTO public.mentor_meetings (school_id, mentor_group_id, meeting_date, summary, action_items, created_by)
      VALUES (v_scse_id, v_mg1, CURRENT_DATE - 7, 'Reviewed midterm progress & attendance stability.', 'Submit open-source internship portfolio draft before next month.', v_fac1_uid);
    END IF;
  END IF;

  -- Hostel, Mess, Gate Passes & Hostel Feedback
  IF NOT EXISTS (SELECT 1 FROM public.hostels WHERE school_id = v_scse_id) THEN
    INSERT INTO public.hostels (school_id, name, code, gender_type, warden_name, warden_phone, total_capacity)
    VALUES (v_scse_id, 'Vivekananda Boys Hostel', 'BH1', 'boys', 'Mr. Srinivas Rao', '+91 9848100111', 240)
    RETURNING id INTO v_hostel_b;
    INSERT INTO public.hostels (school_id, name, code, gender_type, warden_name, warden_phone, total_capacity)
    VALUES (v_scse_id, 'Sarojini Girls Hostel', 'GH1', 'girls', 'Mrs. Lakshmi Devi', '+91 9848100222', 200)
    RETURNING id INTO v_hostel_g;

    INSERT INTO public.hostel_rooms (school_id, hostel_id, room_number, floor_no, capacity, room_type, monthly_fee)
    VALUES (v_scse_id, v_hostel_b, 'B-101', 1, 2, 'ac', 5500)
    RETURNING id INTO v_hroom_b;
    INSERT INTO public.hostel_rooms (school_id, hostel_id, room_number, floor_no, capacity, room_type, monthly_fee)
    VALUES (v_scse_id, v_hostel_g, 'G-204', 2, 2, 'ac', 5500)
    RETURNING id INTO v_hroom_g;

    IF v_stu1 IS NOT NULL THEN
      INSERT INTO public.hostel_allocations (school_id, hostel_id, room_id, student_id, bed_no, from_date, status)
      VALUES (v_scse_id, v_hostel_g, v_hroom_g, v_stu1, 'G-204-A', CURRENT_DATE - 90, 'active');
      INSERT INTO public.hostel_gate_passes (school_id, student_id, hostel_id, pass_type, reason, destination, departure_at, expected_return_at, qr_token, status, decided_by, warden_remark)
      VALUES (v_scse_id, v_stu1, v_hostel_g, 'home_visit', 'Family festival weekend', 'Kakinada Town', now() + interval '2 days', now() + interval '4 days', 'GP-GGU-2026-991', 'approved', v_admin_uid, 'Approved by warden office');
      INSERT INTO public.hostel_feedback (school_id, student_id, hostel_id, category, rating, comment, status)
      VALUES (v_scse_id, v_stu1, v_hostel_g, 'mess_food', 4, 'Morning breakfast quality is good; requesting extra millet options on Wednesdays.', 'acknowledged');
    END IF;
    IF v_stu3 IS NOT NULL THEN
      INSERT INTO public.hostel_allocations (school_id, hostel_id, room_id, student_id, bed_no, from_date, status)
      VALUES (v_scse_id, v_hostel_b, v_hroom_b, v_stu3, 'B-101-A', CURRENT_DATE - 90, 'active');
    END IF;
  END IF;

  INSERT INTO public.hostel_mess_menus (school_id, day_of_week, meal_type, menu_items, timings)
  VALUES
    (v_scse_id, 1, 'breakfast', 'Idli, Vada, Groundnut Chutney, Tea/Milk', '07:30 - 09:00'),
    (v_scse_id, 1, 'lunch', 'Steamed Rice, Dal Tadka, Aloo Gobi, Curd, Papad', '12:30 - 14:00'),
    (v_scse_id, 1, 'snacks', 'Punugulu, Ginger Tea', '17:00 - 18:00'),
    (v_scse_id, 1, 'dinner', 'Chapathi, Paneer Butter Masala, Jeera Rice', '19:30 - 21:00'),
    (v_scse_id, 2, 'breakfast', 'Masala Dosa, Sambar, Coffee', '07:30 - 09:00'),
    (v_scse_id, 2, 'lunch', 'Veg Pulao, Rajma Curry, Raita, Salad', '12:30 - 14:00')
  ON CONFLICT (school_id, day_of_week, meal_type) DO NOTHING;

  -- Bus & Transport
  IF NOT EXISTS (SELECT 1 FROM public.transport_routes WHERE school_id = v_scse_id) THEN
    INSERT INTO public.transport_routes (school_id, route_code, route_name, start_point, stops_json, annual_fee, vehicle_no, driver_name, driver_phone, trip_status, current_stop_name, eta_minutes, last_ping_at)
    VALUES
      (v_scse_id, 'R-01', 'Kakinada JNTU Bypass Express', 'JNTU Kakinada Gate', '["Bhanugudi","Sarpavaram Junction","ADB Road","GGU Main Campus"]'::jsonb, 18000, 'AP05 TD 4412', 'K. Subbarao', '+91 9848223344', 'on_campus', 'GGU Main Campus', 0, now())
    RETURNING id INTO v_route1;

    INSERT INTO public.transport_routes (school_id, route_code, route_name, start_point, stops_json, annual_fee, vehicle_no, driver_name, driver_phone, trip_status, current_stop_name, eta_minutes, last_ping_at)
    VALUES
      (v_scse_id, 'R-02', 'Rajahmundry Gokavaram Bus', 'Gokavaram Bus Stand', '["Morampudi","Diwancheruvu","Rajanagaram","GGU Campus"]'::jsonb, 20000, 'AP05 TD 8821', 'P. Venkat Rao', '+91 9848556677', 'morning_pickup', 'Rajanagaram Junction', 12, now())
    RETURNING id INTO v_route2;

    IF v_stu2 IS NOT NULL AND v_route1 IS NOT NULL THEN
      INSERT INTO public.transport_allocations (school_id, route_id, student_id, boarding_stop, pass_number, valid_until, status)
      VALUES (v_scse_id, v_route1, v_stu2, 'Sarpavaram Junction', 'BUS-GGU-2026-0501', '2026-05-31', 'active')
      ON CONFLICT (school_id, student_id, route_id) DO NOTHING;
    END IF;
  END IF;

  -- Library Catalog & Issues
  IF NOT EXISTS (SELECT 1 FROM public.library_books WHERE school_id = v_scse_id) THEN
    INSERT INTO public.library_books (school_id, isbn, title, author, publisher, category, shelf_code, total_copies, available_copies)
    VALUES (v_scse_id, '978-0078022159', 'Database System Concepts', 'Silberschatz, Korth & Sudarshan', 'McGraw Hill', 'Computer Science', 'CS-A12', 12, 11)
    RETURNING id INTO v_book1;
    INSERT INTO public.library_books (school_id, isbn, title, author, publisher, category, shelf_code, total_copies, available_copies)
    VALUES (v_scse_id, '978-0262033848', 'Introduction to Algorithms (CLRS)', 'Cormen, Leiserson, Rivest, Stein', 'MIT Press', 'Algorithms', 'CS-B04', 10, 10)
    RETURNING id INTO v_book2;
    INSERT INTO public.library_books (school_id, isbn, title, author, publisher, category, shelf_code, total_copies, available_copies)
    VALUES (v_scse_id, '978-1119800361', 'Operating System Concepts', 'Silberschatz & Galvin', 'Wiley', 'Systems', 'CS-C02', 8, 8);

    IF v_stu1_uid IS NOT NULL AND v_book1 IS NOT NULL THEN
      INSERT INTO public.library_issues (school_id, book_id, borrower_profile_id, issued_by, due_at, status)
      VALUES (v_scse_id, v_book1, v_stu1_uid, v_admin_uid, now() + interval '10 days', 'issued');
    END IF;
  END IF;

  -- Clubs, Events, Placements & Scholarships
  IF NOT EXISTS (SELECT 1 FROM public.campus_clubs WHERE school_id = v_scse_id) THEN
    INSERT INTO public.campus_clubs (school_id, name, category, description, coordinator_faculty_id, meeting_schedule)
    VALUES (v_scse_id, 'GGU Google Developers & Coding Club', 'Technology', 'Competitive programming, Flutter mobile dev and cloud study jams.', v_fac1, 'Wednesdays 4:00 PM @ Seminar Hall')
    RETURNING id INTO v_club1;

    INSERT INTO public.campus_events (school_id, club_id, title, event_type, venue, start_at, end_at, max_participants, description, created_by)
    VALUES (v_scse_id, v_club1, 'Catalyst Buildathon 2026', 'hackathon', 'GGU Innovation Auditorium', now() + interval '10 days', now() + interval '11 days', 200, '24-hour full-stack & AI hackathon across all GGU schools.', v_admin_uid);
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.placement_drives WHERE school_id = v_scse_id) THEN
    INSERT INTO public.placement_drives (school_id, company_name, role_title, package_lpa, location, min_cgpa, max_backlogs, eligible_branches, drive_date, description, status, created_by)
    VALUES (v_scse_id, 'TCS Digital & Prime', 'Systems Engineer (Digital)', '7.0 - 9.0 LPA', 'Hyderabad / Bengaluru', 7.5, 0, ARRAY['CSE','ECE'], CURRENT_DATE + 18, 'Full-stack cloud engineering role with coding aptitude & technical round.', 'open', v_admin_uid)
    RETURNING id INTO v_drive1;
    INSERT INTO public.placement_drives (school_id, company_name, role_title, package_lpa, location, min_cgpa, max_backlogs, eligible_branches, drive_date, description, status, created_by)
    VALUES (v_scse_id, 'Infosys Specialist Programmer', 'Specialist Programmer', '9.5 LPA', 'Pune / Hyderabad', 8.0, 0, ARRAY['CSE'], CURRENT_DATE + 25, 'Backend distributed systems hiring drive for pre-final & final cohorts.', 'open', v_admin_uid);

    IF v_stu1 IS NOT NULL AND v_drive1 IS NOT NULL THEN
      INSERT INTO public.placement_applications (school_id, drive_id, student_id, cgpa_snapshot, status)
      VALUES (v_scse_id, v_drive1, v_stu1, 9.3, 'applied')
      ON CONFLICT (drive_id, student_id) DO NOTHING;
    END IF;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.scholarships WHERE school_id = v_scse_id) THEN
    INSERT INTO public.scholarships (school_id, name, provider, amount, eligibility_criteria, deadline)
    VALUES (v_scse_id, 'GGU Chancellor Merit Scholarship', 'merit', 25000, 'SGPA >= 9.0 with >= 85% semester attendance.', CURRENT_DATE + 20)
    RETURNING id INTO v_schol1;
    INSERT INTO public.scholarships (school_id, name, provider, amount, eligibility_criteria, deadline)
    VALUES (v_scse_id, 'AP Higher Education Fee Reimbursement', 'government', 35000, 'Eligible EAPCET rank holders with verified income proof.', CURRENT_DATE + 30);

    IF v_stu1 IS NOT NULL AND v_schol1 IS NOT NULL THEN
      INSERT INTO public.scholarship_applications (school_id, scholarship_id, student_id, statement, annual_family_income, status)
      VALUES (v_scse_id, v_schol1, v_stu1, 'Maintained 9.3 CGPA and represented SCSE at Smart India Hackathon finals.', 380000, 'verified')
      ON CONFLICT (scholarship_id, student_id) DO NOTHING;
    END IF;
  END IF;

  -- Services: Document Requests, Surveys, Helpdesk & Notifications
  IF v_stu1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.document_requests WHERE school_id = v_scse_id) THEN
    INSERT INTO public.document_requests (school_id, student_id, document_type, purpose, status)
    VALUES (v_scse_id, v_stu1, 'study_conduct', 'Required for Summer Cloud Internship background verification.', 'pending');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.feedback_surveys WHERE school_id = v_scse_id) THEN
    INSERT INTO public.feedback_surveys (school_id, title, target_role, subject_id, faculty_id, questions_json, is_active, created_by)
    VALUES (v_scse_id, 'Mid-Semester Course & Teaching Quality Survey', 'student', v_sub1, v_fac1, '[{"q":"Clarity of DBMS concepts and practical examples?","type":"rating"},{"q":"Suggestions to improve lab exercises?","type":"text"}]'::jsonb, true, v_admin_uid);
  END IF;

  IF v_stu3_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.helpdesk_tickets WHERE school_id = v_scse_id) THEN
    INSERT INTO public.helpdesk_tickets (school_id, requester_profile_id, category, subject, description, priority, status)
    VALUES (v_scse_id, v_stu3_uid, 'it', 'Campus Wi-Fi Lab Access Renewal', 'Unable to connect Ubuntu laptop in CS-Lab-1 after password update.', 'normal', 'open');
  END IF;

  IF v_stu1_uid IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.notifications WHERE user_id = v_stu1_uid) THEN
    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json, is_read)
    VALUES
      (v_scse_id, v_stu1_uid, 'results', 'Mid-Semester Examination I Results Published', 'Your SGPA 9.5 report card is ready to view and download.', '{}'::jsonb, false),
      (v_scse_id, v_stu1_uid, 'certificates', 'Bonafide Certificate Issued', 'Official certificate GGU-BON-2026-0099 is ready with QR verification.', '{}'::jsonb, false);
  END IF;
END $$;
