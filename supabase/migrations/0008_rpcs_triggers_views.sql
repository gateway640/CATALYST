-- Catalyst Migration 0008: Core Transactional RPCs, Triggers, Views & Audit Hooks

ALTER TABLE public.attendance_sessions
  ADD COLUMN IF NOT EXISTS idempotency_key text;

CREATE UNIQUE INDEX IF NOT EXISTS idx_attendance_sessions_idem
  ON public.attendance_sessions(college_id, idempotency_key)
  WHERE idempotency_key IS NOT NULL;

-- =============================================================================
-- 1. UPDATED_AT & AUDIT TRIGGERS FOR NEW SENSITIVE TABLES
-- =============================================================================
DO $$
DECLARE
  tbl text;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
    'syllabus_units', 'attendance_summary', 'question_banks', 'question_papers',
    'quizzes', 'omr_exams', 'device_tokens'
  ]
  LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS trg_%s_updated_at ON public.%I;', tbl, tbl);
    EXECUTE format('CREATE TRIGGER trg_%s_updated_at BEFORE UPDATE ON public.%I FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();', tbl, tbl);
  END LOOP;

  FOREACH tbl IN ARRAY ARRAY[
    'exams', 'exam_marks', 'leave_requests', 'fee_payments',
    'issued_certificates', 'omr_results', 'faculty_permissions'
  ]
  LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS trg_audit_%s ON public.%I;', tbl, tbl);
    EXECUTE format('CREATE TRIGGER trg_audit_%s AFTER INSERT OR UPDATE OR DELETE ON public.%I FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();', tbl, tbl);
  END LOOP;
END $$;

-- =============================================================================
-- 2. IDENTITY & SELF-SERVICE RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.complete_forced_password_change()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;

  UPDATE public.profiles
  SET must_change_password = false,
      status = 'active',
      updated_at = now()
  WHERE id = v_uid;

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.accept_consent()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;

  UPDATE public.profiles
  SET consent_accepted_at = COALESCE(consent_accepted_at, now()),
      updated_at = now()
  WHERE id = v_uid;

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.update_own_contact_details(
  p_phone text DEFAULT NULL,
  p_avatar_path text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;

  IF private.is_blocked_by_maintenance(private.current_user_college_id()) THEN
    RAISE EXCEPTION 'Blocked by maintenance or suspension' USING ERRCODE = '42501';
  END IF;

  UPDATE public.profiles
  SET phone = COALESCE(NULLIF(trim(p_phone), ''), phone),
      avatar_path = COALESCE(NULLIF(trim(p_avatar_path), ''), avatar_path),
      updated_at = now()
  WHERE id = v_uid;

  RETURN jsonb_build_object('ok', true);
END;
$$;

-- =============================================================================
-- 3. MAINTENANCE & PEOPLE LIFECYCLE RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.set_maintenance(
  p_scope text,
  p_college_id uuid DEFAULT NULL,
  p_enabled boolean DEFAULT false,
  p_message text DEFAULT NULL,
  p_ends_at timestamptz DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT private.is_super_admin() THEN
    RAISE EXCEPTION 'Only Super Admin can toggle maintenance mode' USING ERRCODE = '42501';
  END IF;

  IF p_scope = 'global' THEN
    UPDATE public.platform_settings
    SET maintenance_enabled = p_enabled,
        maintenance_message = COALESCE(NULLIF(trim(p_message), ''), maintenance_message),
        maintenance_ends_at = p_ends_at,
        updated_by = (SELECT auth.uid()),
        updated_at = now()
    WHERE id = 1;
  ELSIF p_scope = 'college' AND p_college_id IS NOT NULL THEN
    UPDATE public.college_settings
    SET maintenance_enabled = p_enabled,
        maintenance_message = COALESCE(NULLIF(trim(p_message), ''), maintenance_message),
        maintenance_ends_at = p_ends_at,
        updated_at = now()
    WHERE college_id = p_college_id;
  ELSE
    RAISE EXCEPTION 'Invalid maintenance scope' USING ERRCODE = '22023';
  END IF;

  RETURN jsonb_build_object('ok', true, 'scope', p_scope, 'enabled', p_enabled);
END;
$$;

CREATE OR REPLACE FUNCTION public.transfer_student(
  p_student_id uuid,
  p_target_section_id uuid,
  p_reason text DEFAULT 'Section/Class transfer'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_college_id uuid;
  v_acad_year_id uuid;
  v_role text := private.current_user_role();
  v_caller_college uuid := private.current_user_college_id();
  v_can_transfer boolean := false;
BEGIN
  SELECT college_id INTO v_college_id FROM public.students WHERE id = p_student_id;
  IF v_college_id IS NULL THEN
    RAISE EXCEPTION 'Student not found' USING ERRCODE = 'P0002';
  END IF;

  IF NOT private.is_super_admin() THEN
    IF v_college_id <> v_caller_college OR private.is_blocked_by_maintenance(v_college_id) THEN
      RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
    END IF;
    IF v_role = 'college_admin' THEN
      v_can_transfer := true;
    ELSIF v_role = 'faculty' THEN
      SELECT EXISTS(
        SELECT 1 FROM public.faculty f
        JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
        WHERE f.profile_id = (SELECT auth.uid()) AND fp.can_manage_attendance_exceptions = true
      ) INTO v_can_transfer;
    END IF;
    IF NOT v_can_transfer THEN
      RAISE EXCEPTION 'Insufficient privilege to transfer student' USING ERRCODE = '42501';
    END IF;
  END IF;

  SELECT c.academic_year_id INTO v_acad_year_id
  FROM public.sections s
  JOIN public.classes c ON c.id = s.class_id
  WHERE s.id = p_target_section_id AND s.college_id = v_college_id;

  IF v_acad_year_id IS NULL THEN
    RAISE EXCEPTION 'Target section not found in college' USING ERRCODE = 'P0002';
  END IF;

  -- Close or move current enrollment for that academic year cleanly
  UPDATE public.class_enrollments
  SET section_id = p_target_section_id,
      status = 'active',
      updated_at = now()
  WHERE student_id = p_student_id
    AND academic_year_id = v_acad_year_id;

  IF NOT FOUND THEN
    INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, college_id, status)
    VALUES (p_student_id, p_target_section_id, v_acad_year_id, v_college_id, 'active');
  END IF;

  INSERT INTO public.audit_logs (actor_id, actor_role, college_id, action, entity, entity_id, after_json)
  VALUES ((SELECT auth.uid()), v_role, v_college_id, 'TRANSFER_STUDENT', 'students', p_student_id::text,
          jsonb_build_object('target_section_id', p_target_section_id, 'reason', p_reason));

  RETURN jsonb_build_object('ok', true, 'student_id', p_student_id, 'target_section_id', p_target_section_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.promote_class(
  p_source_class_id uuid,
  p_target_section_id uuid,
  p_dry_run boolean DEFAULT true,
  p_hold_back_ids uuid[] DEFAULT '{}'
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_college_id uuid;
  v_target_ay uuid;
  v_promoted int := 0;
  v_held int := 0;
  v_preview jsonb;
BEGIN
  SELECT college_id INTO v_college_id FROM public.classes WHERE id = p_source_class_id;
  IF v_college_id IS NULL OR NOT (private.is_super_admin() OR private.is_college_admin(v_college_id)) THEN
    RAISE EXCEPTION 'Only College Admin can promote a class' USING ERRCODE = '42501';
  END IF;

  SELECT c.academic_year_id INTO v_target_ay
  FROM public.sections s
  JOIN public.classes c ON c.id = s.class_id
  WHERE s.id = p_target_section_id AND s.college_id = v_college_id;

  IF v_target_ay IS NULL THEN
    RAISE EXCEPTION 'Target section not found in college' USING ERRCODE = 'P0002';
  END IF;

  SELECT jsonb_agg(jsonb_build_object(
    'student_id', ce.student_id,
    'pin_number', st.pin_number,
    'full_name', pr.full_name,
    'action', CASE WHEN ce.student_id = ANY(p_hold_back_ids) THEN 'detained' ELSE 'promote' END
  )) INTO v_preview
  FROM public.class_enrollments ce
  JOIN public.sections sec ON sec.id = ce.section_id
  JOIN public.students st ON st.id = ce.student_id
  JOIN public.profiles pr ON pr.id = st.profile_id
  WHERE sec.class_id = p_source_class_id AND ce.status = 'active';

  IF p_dry_run THEN
    RETURN jsonb_build_object('dry_run', true, 'students', COALESCE(v_preview, '[]'::jsonb));
  END IF;

  -- Mark detained students
  UPDATE public.class_enrollments ce
  SET status = 'detained', updated_at = now()
  FROM public.sections sec
  WHERE ce.section_id = sec.id
    AND sec.class_id = p_source_class_id
    AND ce.status = 'active'
    AND ce.student_id = ANY(p_hold_back_ids);
  GET DIAGNOSTICS v_held = ROW_COUNT;

  -- Mark remaining active as promoted and enroll into target academic year/section
  WITH promoted_rows AS (
    UPDATE public.class_enrollments ce
    SET status = 'promoted', updated_at = now()
    FROM public.sections sec
    WHERE ce.section_id = sec.id
      AND sec.class_id = p_source_class_id
      AND ce.status = 'active'
      AND NOT (ce.student_id = ANY(p_hold_back_ids))
    RETURNING ce.student_id, ce.roll_number
  )
  INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, college_id, roll_number, status)
  SELECT student_id, p_target_section_id, v_target_ay, v_college_id, roll_number, 'active'
  FROM promoted_rows
  ON CONFLICT (student_id, academic_year_id) DO UPDATE
    SET section_id = EXCLUDED.section_id, status = 'active', updated_at = now();
  GET DIAGNOSTICS v_promoted = ROW_COUNT;

  RETURN jsonb_build_object('dry_run', false, 'promoted_count', v_promoted, 'detained_count', v_held);
END;
$$;

-- =============================================================================
-- 4. ATTENDANCE & LEAVE RPCs (With Summary + Shortage Notifications)
-- =============================================================================
CREATE OR REPLACE FUNCTION public.save_attendance_batch(
  p_college_id uuid,
  p_section_id uuid,
  p_subject_id uuid,
  p_faculty_id uuid,
  p_session_date date,
  p_topic_covered text DEFAULT NULL,
  p_idempotency_key text DEFAULT NULL,
  p_records jsonb DEFAULT '[]'::jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_role text := private.current_user_role();
  v_session_id uuid;
  v_rec jsonb;
  v_stu_id uuid;
  v_status text;
  v_approved_leave boolean;
  v_threshold numeric(5,2);
  v_pct numeric(5,2);
  v_stu_profile uuid;
  v_subj_name text;
BEGIN
  IF v_uid IS NULL OR private.is_blocked_by_maintenance(p_college_id) THEN
    RAISE EXCEPTION 'Unauthorized or maintenance active' USING ERRCODE = '42501';
  END IF;

  IF NOT (private.is_college_admin(p_college_id) OR (v_role = 'faculty' AND private.current_user_college_id() = p_college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  -- Check if an identical session already exists by idempotency key or section/subject/date
  IF p_idempotency_key IS NOT NULL AND p_idempotency_key <> '' THEN
    SELECT id INTO v_session_id FROM public.attendance_sessions
    WHERE college_id = p_college_id AND idempotency_key = p_idempotency_key
    LIMIT 1;
  END IF;

  IF v_session_id IS NULL THEN
    SELECT id INTO v_session_id
    FROM public.attendance_sessions
    WHERE college_id = p_college_id
      AND section_id = p_section_id
      AND subject_id = p_subject_id
      AND session_date = p_session_date
    ORDER BY created_at DESC
    LIMIT 1;
  END IF;

  IF v_session_id IS NULL THEN
    INSERT INTO public.attendance_sessions (
      college_id, section_id, subject_id, faculty_id, session_date, topic_covered, idempotency_key, is_finalized, client_created_at
    ) VALUES (
      p_college_id, p_section_id, p_subject_id, p_faculty_id, p_session_date, NULLIF(trim(p_topic_covered), ''), NULLIF(trim(p_idempotency_key), ''), true, now()
    )
    RETURNING id INTO v_session_id;
  ELSE
    UPDATE public.attendance_sessions
    SET topic_covered = COALESCE(NULLIF(trim(p_topic_covered), ''), topic_covered),
        updated_at = now()
    WHERE id = v_session_id;
  END IF;

  SELECT attendance_threshold_pct INTO v_threshold FROM public.colleges WHERE id = p_college_id;
  SELECT name INTO v_subj_name FROM public.subjects WHERE id = p_subject_id;

  FOR v_rec IN SELECT * FROM jsonb_array_elements(p_records)
  LOOP
    v_stu_id := (v_rec->>'student_id')::uuid;
    v_status := v_rec->>'status';

    -- Check approved student leave covering session_date -> upgrade absent to excused if on approved leave
    SELECT profile_id INTO v_stu_profile FROM public.students WHERE id = v_stu_id;
    SELECT EXISTS(
      SELECT 1 FROM public.leave_requests lr
      WHERE lr.applicant_id = v_stu_profile
        AND lr.college_id = p_college_id
        AND lr.status = 'approved'
        AND p_session_date BETWEEN lr.start_date AND lr.end_date
    ) INTO v_approved_leave;

    IF v_approved_leave AND v_status = 'absent' THEN
      v_status := 'excused';
    END IF;

    INSERT INTO public.attendance_records (
      session_id, student_id, college_id, status, remarks, marked_by, client_updated_at
    ) VALUES (
      v_session_id, v_stu_id, p_college_id, v_status, v_rec->>'remarks', v_uid, now()
    )
    ON CONFLICT (session_id, student_id) DO UPDATE
      SET status = EXCLUDED.status,
          remarks = EXCLUDED.remarks,
          marked_by = EXCLUDED.marked_by,
          updated_at = now();

    -- Refresh attendance_summary for this student & subject
    INSERT INTO public.attendance_summary (college_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    SELECT
      p_college_id,
      v_stu_id,
      p_subject_id,
      COUNT(*)::int,
      COUNT(*) FILTER (WHERE ar.status = 'present')::int,
      COUNT(*) FILTER (WHERE ar.status = 'late')::int,
      COUNT(*) FILTER (WHERE ar.status = 'excused')::int,
      ROUND(
        CASE WHEN COUNT(*) = 0 THEN 0
        ELSE (COUNT(*) FILTER (WHERE ar.status IN ('present','late','excused'))::numeric * 100.0 / COUNT(*))
        END, 2
      )
    FROM public.attendance_records ar
    JOIN public.attendance_sessions ases ON ases.id = ar.session_id
    WHERE ar.student_id = v_stu_id AND ases.subject_id = p_subject_id
    ON CONFLICT (student_id, subject_id) DO UPDATE
      SET total_sessions = EXCLUDED.total_sessions,
          present_count = EXCLUDED.present_count,
          late_count = EXCLUDED.late_count,
          excused_count = EXCLUDED.excused_count,
          percentage = EXCLUDED.percentage,
          updated_at = now()
    RETURNING percentage INTO v_pct;

    -- Emit shortage notification if below threshold
    IF v_stu_profile IS NOT NULL AND v_pct < COALESCE(v_threshold, 75.0) THEN
      INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
      VALUES (
        p_college_id,
        v_stu_profile,
        'attendance',
        'Attendance shortage alert',
        format('Your attendance in %s is now %s%% (below %s%% threshold).', COALESCE(v_subj_name, 'subject'), v_pct, COALESCE(v_threshold, 75)),
        jsonb_build_object('subject_id', p_subject_id, 'percentage', v_pct)
      );
    END IF;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'session_id', v_session_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_leave(
  p_request_id uuid,
  p_decision text,
  p_remarks text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_req record;
  v_role text := private.current_user_role();
  v_can_approve boolean := false;
BEGIN
  IF p_decision NOT IN ('approved', 'rejected') THEN
    RAISE EXCEPTION 'Decision must be approved or rejected' USING ERRCODE = '22023';
  END IF;

  SELECT * INTO v_req FROM public.leave_requests WHERE id = p_request_id;
  IF v_req IS NULL THEN
    RAISE EXCEPTION 'Leave request not found' USING ERRCODE = 'P0002';
  END IF;

  IF private.is_blocked_by_maintenance(v_req.college_id) THEN
    RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501';
  END IF;

  IF private.is_college_admin(v_req.college_id) OR private.is_super_admin() THEN
    v_can_approve := true;
  ELSIF v_role = 'faculty' AND v_req.college_id = private.current_user_college_id() AND v_req.applicant_role = 'student' THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f
      JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND fp.can_approve_leave = true
    ) INTO v_can_approve;
  END IF;

  IF NOT v_can_approve THEN
    RAISE EXCEPTION 'Not authorized to decide this leave request' USING ERRCODE = '42501';
  END IF;

  UPDATE public.leave_requests
  SET status = p_decision,
      reviewed_by = v_uid,
      review_remarks = p_remarks,
      reviewed_at = now(),
      updated_at = now()
  WHERE id = p_request_id;

  INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
  VALUES (
    v_req.college_id,
    v_req.applicant_id,
    'leave',
    format('Leave request %s', p_decision),
    format('Your %s leave (%s to %s) was %s.%s', v_req.leave_type, v_req.start_date, v_req.end_date, p_decision,
      CASE WHEN p_remarks IS NOT NULL AND p_remarks <> '' THEN ' Note: ' || p_remarks ELSE '' END),
    jsonb_build_object('leave_request_id', p_request_id, 'status', p_decision)
  );

  RETURN jsonb_build_object('ok', true, 'status', p_decision);
END;
$$;

-- =============================================================================
-- 5. EXAMS, MARKS VALIDATION, RESULT COMPUTATION & QUIZZES
-- =============================================================================
CREATE OR REPLACE FUNCTION public.submit_marks(p_exam_subject_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_college_id uuid;
BEGIN
  SELECT college_id INTO v_college_id FROM public.exam_subjects WHERE id = p_exam_subject_id;
  IF v_college_id IS NULL OR private.is_blocked_by_maintenance(v_college_id) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF NOT (private.is_college_admin(v_college_id) OR (private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.exam_marks
  SET status = 'submitted',
      return_comment = NULL,
      updated_at = now()
  WHERE exam_subject_id = p_exam_subject_id
    AND status = 'draft';

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_marks(
  p_exam_subject_id uuid,
  p_action text,
  p_comment text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_college_id uuid;
  v_can boolean := false;
BEGIN
  SELECT college_id INTO v_college_id FROM public.exam_subjects WHERE id = p_exam_subject_id;
  IF v_college_id IS NULL OR private.is_blocked_by_maintenance(v_college_id) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  IF private.is_college_admin(v_college_id) OR private.is_super_admin() THEN
    v_can := true;
  ELSIF private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_college_id THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f
      JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND (fp.can_manage_exams = true OR fp.can_publish_results = true)
    ) INTO v_can;
  END IF;

  IF NOT v_can THEN
    RAISE EXCEPTION 'Not authorized to validate marks' USING ERRCODE = '42501';
  END IF;

  IF p_action = 'approve' THEN
    UPDATE public.exam_marks
    SET status = 'validated',
        validated_by = v_uid,
        validated_at = now(),
        return_comment = NULL,
        updated_at = now()
    WHERE exam_subject_id = p_exam_subject_id
      AND status IN ('draft', 'submitted');
  ELSIF p_action = 'return' THEN
    UPDATE public.exam_marks
    SET status = 'draft',
        return_comment = COALESCE(NULLIF(trim(p_comment), ''), 'Returned for correction'),
        updated_at = now()
    WHERE exam_subject_id = p_exam_subject_id
      AND status IN ('submitted', 'validated');
  ELSE
    RAISE EXCEPTION 'Action must be approve or return' USING ERRCODE = '22023';
  END IF;

  RETURN jsonb_build_object('ok', true, 'action', p_action);
END;
$$;

CREATE OR REPLACE FUNCTION public.publish_exam(p_exam_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_exam record;
  v_can boolean := false;
  v_stu record;
  v_result_id uuid;
  v_pct numeric(5,2);
  v_grade text;
  v_gpa numeric(4,2);
  v_verdict text;
  v_count int := 0;
BEGIN
  SELECT * INTO v_exam FROM public.exams WHERE id = p_exam_id;
  IF v_exam IS NULL THEN
    RAISE EXCEPTION 'Exam not found' USING ERRCODE = 'P0002';
  END IF;

  IF private.is_blocked_by_maintenance(v_exam.college_id) THEN
    RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501';
  END IF;

  IF private.is_college_admin(v_exam.college_id) OR private.is_super_admin() THEN
    v_can := true;
  ELSIF private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_exam.college_id THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f
      JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND fp.can_publish_results = true
    ) INTO v_can;
  END IF;

  IF NOT v_can THEN
    RAISE EXCEPTION 'Not authorized to publish exam results' USING ERRCODE = '42501';
  END IF;

  -- Lock marks as published
  UPDATE public.exam_marks em
  SET status = 'published',
      validated_by = COALESCE(validated_by, v_uid),
      validated_at = COALESCE(validated_at, now()),
      updated_at = now()
  FROM public.exam_subjects es
  WHERE em.exam_subject_id = es.id AND es.exam_id = p_exam_id;

  -- Compute per-student results
  FOR v_stu IN
    SELECT
      em.student_id,
      st.profile_id,
      SUM(COALESCE(em.marks_obtained, 0)) AS total_obt,
      SUM(es.max_marks) AS total_max,
      BOOL_AND(NOT em.is_absent AND COALESCE(em.marks_obtained, 0) >= es.pass_marks) AS all_passed,
      BOOL_AND(em.is_absent) AS all_absent
    FROM public.exam_marks em
    JOIN public.exam_subjects es ON es.id = em.exam_subject_id
    JOIN public.students st ON st.id = em.student_id
    WHERE es.exam_id = p_exam_id
    GROUP BY em.student_id, st.profile_id
  LOOP
    v_pct := CASE WHEN v_stu.total_max > 0 THEN ROUND((v_stu.total_obt * 100.0 / v_stu.total_max), 2) ELSE 0 END;
    v_grade := CASE
      WHEN v_pct >= 90 THEN 'O'
      WHEN v_pct >= 80 THEN 'A+'
      WHEN v_pct >= 70 THEN 'A'
      WHEN v_pct >= 60 THEN 'B+'
      WHEN v_pct >= 50 THEN 'B'
      WHEN v_pct >= 40 THEN 'C'
      ELSE 'F'
    END;
    v_gpa := CASE
      WHEN NOT v_stu.all_passed THEN 0.0
      WHEN v_pct >= 90 THEN 10.0
      WHEN v_pct >= 80 THEN 9.0
      WHEN v_pct >= 70 THEN 8.0
      WHEN v_pct >= 60 THEN 7.0
      WHEN v_pct >= 50 THEN 6.0
      WHEN v_pct >= 40 THEN 5.0
      ELSE 0.0
    END;
    v_verdict := CASE WHEN v_stu.all_absent THEN 'absent' WHEN v_stu.all_passed THEN 'pass' ELSE 'fail' END;

    INSERT INTO public.results (
      college_id, exam_id, term_id, student_id, version, total_marks, max_total, percentage, grade, sgpa, cgpa, verdict, published_at
    ) VALUES (
      v_exam.college_id, p_exam_id, v_exam.term_id, v_stu.student_id, 1,
      v_stu.total_obt, v_stu.total_max, v_pct, v_grade, v_gpa, v_gpa, v_verdict, now()
    )
    ON CONFLICT (exam_id, student_id, version) DO UPDATE
      SET total_marks = EXCLUDED.total_marks,
          max_total = EXCLUDED.max_total,
          percentage = EXCLUDED.percentage,
          grade = EXCLUDED.grade,
          sgpa = EXCLUDED.sgpa,
          cgpa = EXCLUDED.cgpa,
          verdict = EXCLUDED.verdict,
          published_at = now()
    RETURNING id INTO v_result_id;

    DELETE FROM public.result_subjects WHERE result_id = v_result_id;
    INSERT INTO public.result_subjects (college_id, result_id, exam_subject_id, subject_id, marks_obtained, max_marks, pass_marks, grade, grade_points, is_absent, passed)
    SELECT
      v_exam.college_id, v_result_id, es.id, es.subject_id, em.marks_obtained, es.max_marks, es.pass_marks,
      CASE WHEN em.is_absent THEN 'AB' WHEN COALESCE(em.marks_obtained,0) >= es.pass_marks THEN v_grade ELSE 'F' END,
      v_gpa, em.is_absent, (NOT em.is_absent AND COALESCE(em.marks_obtained,0) >= es.pass_marks)
    FROM public.exam_marks em
    JOIN public.exam_subjects es ON es.id = em.exam_subject_id
    WHERE es.exam_id = p_exam_id AND em.student_id = v_stu.student_id;

    INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
    VALUES (
      v_exam.college_id,
      v_stu.profile_id,
      'results',
      format('Results published: %s', v_exam.name),
      format('Your score is %s / %s (%s%%, %s).', v_stu.total_obt, v_stu.total_max, v_pct, upper(v_verdict)),
      jsonb_build_object('exam_id', p_exam_id, 'result_id', v_result_id)
    );
    v_count := v_count + 1;
  END LOOP;

  -- Assign class ranks
  WITH ranked AS (
    SELECT id, DENSE_RANK() OVER (ORDER BY percentage DESC, total_marks DESC) AS rnk
    FROM public.results
    WHERE exam_id = p_exam_id AND verdict = 'pass'
  )
  UPDATE public.results r SET rank_in_class = ranked.rnk FROM ranked WHERE r.id = ranked.id;

  UPDATE public.exams
  SET is_published = true,
      status = 'published',
      published_at = now(),
      updated_at = now()
  WHERE id = p_exam_id;

  RETURN jsonb_build_object('ok', true, 'published_results', v_count);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_quiz_attempt(
  p_attempt_id uuid,
  p_answers jsonb -- [{ "quiz_question_id": "...", "selected_answer": "A" }]
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_attempt record;
  v_quiz record;
  v_ans jsonb;
  v_qq record;
  v_total_score numeric(6,2) := 0;
  v_max_score numeric(6,2) := 0;
  v_selected jsonb;
  v_correct jsonb;
  v_is_correct boolean;
  v_awarded numeric(5,2);
BEGIN
  SELECT * INTO v_attempt FROM public.quiz_attempts WHERE id = p_attempt_id;
  IF v_attempt IS NULL OR v_attempt.student_id <> private.current_user_student_id() THEN
    RAISE EXCEPTION 'Quiz attempt not found or unauthorized' USING ERRCODE = '42501';
  END IF;
  IF v_attempt.status <> 'in_progress' THEN
    RAISE EXCEPTION 'Attempt already submitted' USING ERRCODE = 'P0001';
  END IF;

  SELECT * INTO v_quiz FROM public.quizzes WHERE id = v_attempt.quiz_id;

  SELECT COALESCE(SUM(marks), 0) INTO v_max_score FROM public.quiz_questions WHERE quiz_id = v_quiz.id;

  FOR v_ans IN SELECT * FROM jsonb_array_elements(p_answers)
  LOOP
    SELECT * INTO v_qq FROM public.quiz_questions
    WHERE id = (v_ans->>'quiz_question_id')::uuid AND quiz_id = v_quiz.id;
    CONTINUE WHEN v_qq IS NULL;

    v_selected := v_ans->'selected_answer';
    v_correct := v_qq.question_snapshot_json->'correct_answer';
    v_is_correct := (v_selected IS NOT NULL AND v_correct IS NOT NULL AND lower(v_selected::text) = lower(v_correct::text));
    v_awarded := CASE
      WHEN v_selected IS NULL OR v_selected::text = 'null' OR v_selected::text = '""' THEN 0
      WHEN v_is_correct THEN v_qq.marks
      ELSE -COALESCE(v_quiz.negative_marking, 0)
    END;
    v_total_score := v_total_score + v_awarded;

    INSERT INTO public.quiz_answers (college_id, attempt_id, quiz_question_id, selected_answer_json, is_correct, marks_awarded)
    VALUES (v_attempt.college_id, p_attempt_id, v_qq.id, v_selected, v_is_correct, v_awarded)
    ON CONFLICT (attempt_id, quiz_question_id) DO UPDATE
      SET selected_answer_json = EXCLUDED.selected_answer_json,
          is_correct = EXCLUDED.is_correct,
          marks_awarded = EXCLUDED.marks_awarded;
  END LOOP;

  UPDATE public.quiz_attempts
  SET submitted_at = now(),
      score = GREATEST(0, v_total_score),
      max_score = v_max_score,
      status = 'graded'
  WHERE id = p_attempt_id;

  RETURN jsonb_build_object('ok', true, 'score', GREATEST(0, v_total_score), 'max_score', v_max_score);
END;
$$;

-- =============================================================================
-- 6. OMR REVIEW & ACCEPTANCE RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.reassign_omr_scan(
  p_scan_id uuid,
  p_student_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_scan record;
  v_pin text;
BEGIN
  SELECT * INTO v_scan FROM public.omr_scans WHERE id = p_scan_id;
  IF v_scan IS NULL THEN
    RAISE EXCEPTION 'OMR scan not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_scan.college_id) OR NOT (private.is_college_admin(v_scan.college_id) OR (private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_scan.college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT pin_number INTO v_pin FROM public.students WHERE id = p_student_id AND college_id = v_scan.college_id;
  IF v_pin IS NULL THEN
    RAISE EXCEPTION 'Student not found in this college' USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.omr_scans
  SET student_id = p_student_id,
      detected_pin = v_pin,
      status = 'matched',
      updated_at = now()
  WHERE id = p_scan_id;

  IF v_scan.omr_exam_id IS NOT NULL THEN
    INSERT INTO public.omr_results (college_id, scan_id, omr_exam_id, student_id, total_score, per_question_json)
    VALUES (v_scan.college_id, p_scan_id, v_scan.omr_exam_id, p_student_id, COALESCE(v_scan.score, 0), COALESCE(v_scan.responses_json, '{}'::jsonb))
    ON CONFLICT (omr_exam_id, student_id) DO UPDATE
      SET scan_id = EXCLUDED.scan_id,
          total_score = EXCLUDED.total_score,
          per_question_json = EXCLUDED.per_question_json;
  END IF;

  RETURN jsonb_build_object('ok', true, 'scan_id', p_scan_id, 'student_id', p_student_id, 'pin', v_pin);
END;
$$;

CREATE OR REPLACE FUNCTION public.accept_omr_scans(
  p_omr_exam_id uuid,
  p_scan_ids uuid[] DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_omr_exam record;
  v_auto_val boolean := false;
  v_scan record;
  v_count int := 0;
BEGIN
  SELECT * INTO v_omr_exam FROM public.omr_exams WHERE id = p_omr_exam_id;
  IF v_omr_exam IS NULL THEN
    RAISE EXCEPTION 'OMR exam not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_omr_exam.college_id) OR NOT (private.is_college_admin(v_omr_exam.college_id) OR (private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_omr_exam.college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT omr_auto_validate INTO v_auto_val FROM public.college_settings WHERE college_id = v_omr_exam.college_id;

  FOR v_scan IN
    SELECT s.*
    FROM public.omr_scans s
    WHERE s.omr_exam_id = p_omr_exam_id
      AND s.student_id IS NOT NULL
      AND s.status IN ('matched', 'processed', 'verified')
      AND (p_scan_ids IS NULL OR s.id = ANY(p_scan_ids))
  LOOP
    INSERT INTO public.exam_marks (
      exam_subject_id, student_id, college_id, marks_obtained, is_absent, source, omr_scan_id, status, entered_by
    ) VALUES (
      v_omr_exam.exam_subject_id, v_scan.student_id, v_omr_exam.college_id, COALESCE(v_scan.score, 0), false,
      'omr', v_scan.id, CASE WHEN v_auto_val THEN 'validated' ELSE 'draft' END, v_uid
    )
    ON CONFLICT (exam_subject_id, student_id) DO UPDATE
      SET marks_obtained = EXCLUDED.marks_obtained,
          source = 'omr',
          omr_scan_id = EXCLUDED.omr_scan_id,
          status = CASE WHEN v_auto_val THEN 'validated' ELSE 'draft' END,
          entered_by = EXCLUDED.entered_by,
          updated_at = now();

    UPDATE public.omr_scans SET status = 'approved', updated_at = now() WHERE id = v_scan.id;
    UPDATE public.omr_results SET pushed_to_marks = true WHERE scan_id = v_scan.id;
    v_count := v_count + 1;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'pushed_count', v_count);
END;
$$;

-- =============================================================================
-- 7. FEES & CERTIFICATES RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.record_fee_payment(
  p_allocation_id uuid,
  p_amount_paid numeric,
  p_payment_mode text DEFAULT 'cash',
  p_transaction_ref text DEFAULT NULL,
  p_remarks text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_alloc record;
  v_new_paid numeric(10,2);
  v_net_due numeric(10,2);
  v_new_status text;
  v_receipt text;
  v_payment_id uuid;
  v_stu_profile uuid;
BEGIN
  SELECT * INTO v_alloc FROM public.fee_allocations WHERE id = p_allocation_id;
  IF v_alloc IS NULL THEN
    RAISE EXCEPTION 'Fee allocation not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_alloc.college_id) OR NOT (private.is_college_admin(v_alloc.college_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_receipt := 'REC-' || to_char(now(), 'YYYYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  INSERT INTO public.fee_payments (
    fee_allocation_id, college_id, receipt_number, amount_paid, payment_mode, transaction_ref, collected_by, remarks
  ) VALUES (
    p_allocation_id, v_alloc.college_id, v_receipt, p_amount_paid, p_payment_mode, p_transaction_ref, v_uid, p_remarks
  ) RETURNING id INTO v_payment_id;

  v_new_paid := v_alloc.paid_amount + p_amount_paid;
  v_net_due := GREATEST(0, v_alloc.assigned_amount - v_alloc.discount_amount);
  v_new_status := CASE WHEN v_new_paid >= v_net_due THEN 'paid' WHEN v_new_paid > 0 THEN 'partial' ELSE 'unpaid' END;

  UPDATE public.fee_allocations
  SET paid_amount = v_new_paid,
      status = v_new_status,
      updated_at = now()
  WHERE id = p_allocation_id;

  SELECT profile_id INTO v_stu_profile FROM public.students WHERE id = v_alloc.student_id;
  IF v_stu_profile IS NOT NULL THEN
    INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
    VALUES (
      v_alloc.college_id, v_stu_profile, 'fees',
      'Fee payment recorded',
      format('Payment of Rs %s recorded (Receipt %s). Status: %s.', p_amount_paid, v_receipt, upper(v_new_status)),
      jsonb_build_object('payment_id', v_payment_id, 'receipt_number', v_receipt)
    );
  END IF;

  RETURN jsonb_build_object('ok', true, 'payment_id', v_payment_id, 'receipt_number', v_receipt, 'status', v_new_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.issue_certificate(
  p_template_id uuid,
  p_student_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_tpl record;
  v_stu record;
  v_cert_no text;
  v_token text;
  v_cert_id uuid;
BEGIN
  SELECT * INTO v_tpl FROM public.certificate_templates WHERE id = p_template_id;
  SELECT * INTO v_stu FROM public.students WHERE id = p_student_id;
  IF v_tpl IS NULL OR v_stu IS NULL OR v_tpl.college_id <> v_stu.college_id THEN
    RAISE EXCEPTION 'Template or student mismatch' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_stu.college_id) OR NOT (private.is_college_admin(v_stu.college_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_cert_no := 'CERT-' || to_char(now(), 'YYYY') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
  v_token := replace(gen_random_uuid()::text, '-', '') || substr(md5(random()::text), 1, 8);

  INSERT INTO public.issued_certificates (
    template_id, student_id, college_id, certificate_number, verification_token, issued_by
  ) VALUES (
    p_template_id, p_student_id, v_stu.college_id, v_cert_no, v_token, v_uid
  ) RETURNING id INTO v_cert_id;

  INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
  VALUES (
    v_stu.college_id, v_stu.profile_id, 'certificates',
    format('Certificate issued: %s', v_tpl.name),
    format('Certificate %s has been issued and is available for download.', v_cert_no),
    jsonb_build_object('certificate_id', v_cert_id, 'certificate_number', v_cert_no)
  );

  RETURN jsonb_build_object('ok', true, 'id', v_cert_id, 'certificate_number', v_cert_no, 'verification_token', v_token);
END;
$$;

CREATE OR REPLACE FUNCTION public.verify_certificate_public(p_token_or_serial text)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_clean text := trim(COALESCE(p_token_or_serial, ''));
  v_row record;
BEGIN
  IF v_clean = '' THEN
    RETURN jsonb_build_object('found', false);
  END IF;

  SELECT
    ic.certificate_number,
    ic.verification_token,
    ic.issue_date,
    ic.is_revoked,
    ct.name AS template_name,
    ct.template_type,
    pr.full_name AS student_name,
    st.pin_number,
    col.name AS college_name,
    col.code AS college_code
  INTO v_row
  FROM public.issued_certificates ic
  JOIN public.certificate_templates ct ON ct.id = ic.template_id
  JOIN public.students st ON st.id = ic.student_id
  JOIN public.profiles pr ON pr.id = st.profile_id
  JOIN public.colleges col ON col.id = ic.college_id
  WHERE ic.verification_token = v_clean OR upper(ic.certificate_number) = upper(v_clean)
  LIMIT 1;

  IF v_row IS NULL THEN
    RETURN jsonb_build_object('found', false);
  END IF;

  RETURN jsonb_build_object(
    'found', true,
    'valid', (NOT v_row.is_revoked),
    'is_revoked', v_row.is_revoked,
    'certificate_number', v_row.certificate_number,
    'template_name', v_row.template_name,
    'template_type', v_row.template_type,
    'student_name', v_row.student_name,
    'pin_number', v_row.pin_number,
    'college_name', v_row.college_name,
    'college_code', v_row.college_code,
    'issue_date', v_row.issue_date
  );
END;
$$;

-- =============================================================================
-- 8. DASHBOARD SUMMARY RPC
-- =============================================================================
CREATE OR REPLACE FUNCTION public.get_role_dashboard_summary()
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_role text := private.current_user_role();
  v_college uuid := private.current_user_college_id();
  v_stu uuid := private.current_user_student_id();
  v_fac uuid := private.current_user_faculty_id();
  v_unread int := 0;
  v_payload jsonb := '{}'::jsonb;
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object('error', 'unauthenticated');
  END IF;

  SELECT COUNT(*)::int INTO v_unread FROM public.notifications WHERE user_id = v_uid AND is_read = false;

  IF v_role = 'college_admin' AND v_college IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'pending_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE college_id = v_college AND status = 'pending'),
      'pending_marks_validation', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE college_id = v_college AND status = 'submitted'),
      'pending_corrections', (SELECT COUNT(*)::int FROM public.attendance_corrections WHERE college_id = v_college AND status = 'pending'),
      'total_fee_dues', (SELECT COALESCE(SUM(GREATEST(0, assigned_amount - discount_amount - paid_amount)), 0) FROM public.fee_allocations WHERE college_id = v_college AND status IN ('unpaid','partial')),
      'students_without_enrollment', (SELECT COUNT(*)::int FROM public.students st WHERE st.college_id = v_college AND st.is_active = true AND NOT EXISTS (SELECT 1 FROM public.class_enrollments ce WHERE ce.student_id = st.id AND ce.status = 'active')),
      'setup_step', (SELECT setup_step FROM public.colleges WHERE id = v_college)
    );
  ELSIF v_role = 'faculty' AND v_college IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'today_periods', (SELECT COUNT(*)::int FROM public.timetables WHERE faculty_id = v_fac AND is_active = true AND day_of_week = EXTRACT(ISODOW FROM CURRENT_DATE)::int),
      'pending_student_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE college_id = v_college AND applicant_role = 'student' AND status = 'pending'),
      'draft_marks_subjects', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE college_id = v_college AND entered_by = v_uid AND status = 'draft'),
      'sessions_taken_today', (SELECT COUNT(*)::int FROM public.attendance_sessions WHERE faculty_id = v_fac AND session_date = CURRENT_DATE)
    );
  ELSIF v_role = 'student' AND v_stu IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'overall_attendance_pct', (SELECT COALESCE(ROUND(AVG(percentage), 1), 0) FROM public.attendance_summary WHERE student_id = v_stu),
      'shortage_subjects', (SELECT COUNT(*)::int FROM public.attendance_summary asum JOIN public.colleges col ON col.id = asum.college_id WHERE asum.student_id = v_stu AND asum.percentage < col.attendance_threshold_pct),
      'published_results_count', (SELECT COUNT(*)::int FROM public.results WHERE student_id = v_stu),
      'pending_fee_balance', (SELECT COALESCE(SUM(GREATEST(0, assigned_amount - discount_amount - paid_amount)), 0) FROM public.fee_allocations WHERE student_id = v_stu AND status IN ('unpaid','partial')),
      'certificates_count', (SELECT COUNT(*)::int FROM public.issued_certificates WHERE student_id = v_stu AND is_revoked = false),
      'ai_used_today', (SELECT COUNT(*)::int FROM public.ai_study_sessions WHERE student_id = v_stu AND created_at >= date_trunc('day', now() AT TIME ZONE 'UTC'))
    );
  ELSE
    v_payload := jsonb_build_object('unread_notifications', v_unread);
  END IF;

  RETURN v_payload;
END;
$$;

-- Grants on public RPCs
GRANT EXECUTE ON FUNCTION public.complete_forced_password_change() TO authenticated;
GRANT EXECUTE ON FUNCTION public.accept_consent() TO authenticated;
GRANT EXECUTE ON FUNCTION public.update_own_contact_details(text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_maintenance(text, uuid, boolean, text, timestamptz) TO authenticated;
GRANT EXECUTE ON FUNCTION public.transfer_student(uuid, uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.promote_class(uuid, uuid, boolean, uuid[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.save_attendance_batch(uuid, uuid, uuid, uuid, date, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.decide_leave(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_marks(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_marks(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.publish_exam(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_quiz_attempt(uuid, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.reassign_omr_scan(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.accept_omr_scans(uuid, uuid[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.record_fee_payment(uuid, numeric, text, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.issue_certificate(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.verify_certificate_public(text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_role_dashboard_summary() TO authenticated;
