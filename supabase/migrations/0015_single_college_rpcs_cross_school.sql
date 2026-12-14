-- Catalyst Migration 0015: Single-College RPCs, Cross-School Workflows & Views

-- =============================================================================
-- 1. SELF-SERVICE & MAINTENANCE RPCs
-- =============================================================================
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

  IF private.is_blocked_by_maintenance(private.current_user_school_id()) THEN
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

CREATE OR REPLACE FUNCTION public.set_maintenance(
  p_scope text,
  p_school_id uuid DEFAULT NULL,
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

  IF p_scope IN ('college', 'global') THEN
    UPDATE public.institution_settings
    SET maintenance_enabled = p_enabled,
        maintenance_message = COALESCE(NULLIF(trim(p_message), ''), maintenance_message),
        maintenance_ends_at = p_ends_at,
        updated_by = (SELECT auth.uid()),
        updated_at = now()
    WHERE id = 1;
  ELSIF p_scope = 'school' AND p_school_id IS NOT NULL THEN
    UPDATE public.schools
    SET maintenance_enabled = p_enabled,
        maintenance_message = COALESCE(NULLIF(trim(p_message), ''), maintenance_message),
        maintenance_ends_at = p_ends_at,
        updated_at = now()
    WHERE id = p_school_id;
  ELSE
    RAISE EXCEPTION 'Invalid maintenance scope' USING ERRCODE = '22023';
  END IF;

  RETURN jsonb_build_object('ok', true, 'scope', p_scope, 'enabled', p_enabled);
END;
$$;

-- =============================================================================
-- 2. ROLE DASHBOARD SUMMARY & SCHOOL COMPARISON METRICS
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
  v_school uuid := private.current_user_school_id();
  v_stu uuid := private.current_user_student_id();
  v_fac uuid := private.current_user_faculty_id();
  v_unread int := 0;
  v_payload jsonb := '{}'::jsonb;
  v_att_pct numeric := 100.0;
  v_latest_sgpa numeric;
  v_threshold numeric := 75.0;
  v_schools_cmp jsonb := '[]'::jsonb;
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object('error', 'unauthenticated');
  END IF;

  SELECT COUNT(*)::int INTO v_unread
  FROM public.notifications WHERE user_id = v_uid AND is_read = false;

  IF v_role = 'super_admin' THEN
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', s.id,
      'name', s.name,
      'code', s.code,
      'status', s.status,
      'maintenance_enabled', s.maintenance_enabled,
      'students_count', (SELECT COUNT(*)::int FROM public.students st WHERE st.school_id = s.id AND st.is_active = true),
      'faculty_count', (SELECT COUNT(*)::int FROM public.faculty fc WHERE fc.school_id = s.id AND fc.is_active = true),
      'departments_count', (SELECT COUNT(*)::int FROM public.departments dp WHERE dp.school_id = s.id),
      'avg_attendance_pct', (SELECT COALESCE(ROUND(AVG(asum.percentage), 1), 100.0) FROM public.attendance_summary asum WHERE asum.school_id = s.id),
      'published_exams', (SELECT COUNT(*)::int FROM public.exams ex WHERE ex.school_id = s.id AND ex.is_published = true),
      'pending_leaves', (SELECT COUNT(*)::int FROM public.leave_requests lr WHERE lr.school_id = s.id AND lr.status = 'pending')
    ) ORDER BY s.name), '[]'::jsonb)
    INTO v_schools_cmp
    FROM public.schools s WHERE s.deleted_at IS NULL;

    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'pending_domain_events', (SELECT COUNT(*)::int FROM public.domain_events WHERE status IN ('pending','retry')),
      'dead_letter_events', (SELECT COUNT(*)::int FROM public.domain_events WHERE status = 'dead_letter'),
      'total_schools', (SELECT COUNT(*)::int FROM public.schools WHERE deleted_at IS NULL),
      'active_schools', (SELECT COUNT(*)::int FROM public.schools WHERE deleted_at IS NULL AND status = 'active'),
      'total_students', (SELECT COUNT(*)::int FROM public.students WHERE is_active = true),
      'total_faculty', (SELECT COUNT(*)::int FROM public.faculty WHERE is_active = true),
      'pending_cross_school_requests', (SELECT COUNT(*)::int FROM public.cross_school_requests WHERE status IN ('pending','source_approved','target_approved')),
      'pending_exam_approvals', (SELECT COUNT(*)::int FROM public.exams WHERE status = 'pending_super_admin'),
      'schools_comparison', v_schools_cmp
    );
  ELSIF v_role = 'school_admin' AND v_school IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'total_students', (SELECT COUNT(*)::int FROM public.students WHERE school_id = v_school AND is_active = true),
      'total_faculty', (SELECT COUNT(*)::int FROM public.faculty WHERE school_id = v_school AND is_active = true),
      'total_departments', (SELECT COUNT(*)::int FROM public.departments WHERE school_id = v_school),
      'total_classes', (SELECT COUNT(*)::int FROM public.classes WHERE school_id = v_school),
      'total_sections', (SELECT COUNT(*)::int FROM public.sections WHERE school_id = v_school),
      'published_exams', (SELECT COUNT(*)::int FROM public.exams WHERE school_id = v_school AND is_published = true),
      'pending_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE school_id = v_school AND status = 'pending'),
      'pending_marks_validation', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE school_id = v_school AND status = 'submitted'),
      'pending_corrections', (SELECT COUNT(*)::int FROM public.attendance_corrections WHERE school_id = v_school AND status = 'pending'),
      'pending_revaluations', (SELECT COUNT(*)::int FROM public.revaluation_requests WHERE school_id = v_school AND status = 'pending'),
      'pending_cross_school_requests', (SELECT COUNT(*)::int FROM public.cross_school_requests WHERE (source_school_id = v_school OR target_school_id = v_school) AND status IN ('pending','source_approved','target_approved')),
      'total_fee_dues', (SELECT COALESCE(SUM(GREATEST(0, assigned_amount - discount_amount - paid_amount)), 0) FROM public.fee_allocations WHERE school_id = v_school AND status IN ('unpaid','partial')),
      'students_without_enrollment', (SELECT COUNT(*)::int FROM public.students st WHERE st.school_id = v_school AND st.is_active = true AND NOT EXISTS (SELECT 1 FROM public.class_enrollments ce WHERE ce.student_id = st.id AND ce.status = 'active')),
      'setup_step', (SELECT setup_step FROM public.schools WHERE id = v_school)
    );
  ELSIF v_role = 'faculty' AND v_school IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'today_periods', (SELECT COUNT(*)::int FROM public.timetables WHERE faculty_id = v_fac AND is_active = true AND day_of_week = EXTRACT(ISODOW FROM CURRENT_DATE)::int),
      'assigned_subjects', (SELECT COUNT(*)::int FROM public.teaching_assignments WHERE faculty_id = v_fac),
      'cross_school_assignments', (SELECT COUNT(*)::int FROM public.teaching_assignments WHERE faculty_id = v_fac AND is_cross_school = true),
      'pending_student_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE school_id = v_school AND applicant_role = 'student' AND status = 'pending'),
      'draft_marks', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE entered_by = v_uid AND status = 'draft'),
      'sessions_taken_today', (SELECT COUNT(*)::int FROM public.attendance_sessions WHERE faculty_id = v_fac AND session_date = CURRENT_DATE)
    );
  ELSIF v_role = 'student' AND v_stu IS NOT NULL THEN
    SELECT COALESCE(
      (SELECT s.attendance_threshold_pct FROM public.schools s WHERE s.id = v_school),
      (SELECT ins.attendance_threshold_pct FROM public.institution_settings ins WHERE ins.id = 1),
      75.0
    ) INTO v_threshold;

    SELECT COALESCE(
      ROUND(
        CASE WHEN SUM(total_sessions) = 0 OR SUM(total_sessions) IS NULL THEN 100.0
        ELSE ((SUM(present_count) + SUM(late_count) + SUM(excused_count))::numeric * 100.0 / SUM(total_sessions))
        END, 1
      ), 100.0
    ) INTO v_att_pct FROM public.attendance_summary WHERE student_id = v_stu;

    SELECT sgpa INTO v_latest_sgpa FROM public.results WHERE student_id = v_stu ORDER BY published_at DESC LIMIT 1;

    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'attendance_pct', v_att_pct,
      'shortage_subjects', (SELECT COUNT(*)::int FROM public.attendance_summary asum WHERE asum.student_id = v_stu AND asum.percentage < v_threshold),
      'published_results', (SELECT COUNT(*)::int FROM public.results WHERE student_id = v_stu),
      'latest_sgpa', v_latest_sgpa,
      'pending_fee_amount', (SELECT COALESCE(SUM(GREATEST(0, assigned_amount - discount_amount - paid_amount)), 0) FROM public.fee_allocations WHERE student_id = v_stu AND status IN ('unpaid','partial')),
      'certificates_count', (SELECT COUNT(*)::int FROM public.issued_certificates WHERE student_id = v_stu AND is_revoked = false),
      'ai_used_today', (SELECT COUNT(*)::int FROM public.ai_study_sessions WHERE student_id = v_stu AND created_at >= date_trunc('day', now() AT TIME ZONE 'UTC'))
    );
  ELSE
    v_payload := jsonb_build_object('unread_notifications', v_unread);
  END IF;

  RETURN v_payload;
END;
$$;

-- =============================================================================
-- 3. TRANSFER, CLASS PROMOTION & CROSS-SCHOOL COORDINATION RPCs
-- =============================================================================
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
  v_school_id uuid;
  v_acad_year_id uuid;
  v_role text := private.current_user_role();
  v_caller_school uuid := private.current_user_school_id();
  v_can_transfer boolean := false;
BEGIN
  SELECT school_id INTO v_school_id FROM public.students WHERE id = p_student_id;
  IF v_school_id IS NULL THEN
    RAISE EXCEPTION 'Student not found' USING ERRCODE = 'P0002';
  END IF;

  IF NOT private.is_super_admin() THEN
    IF v_school_id <> v_caller_school OR private.is_blocked_by_maintenance(v_school_id) THEN
      RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
    END IF;
    IF v_role = 'school_admin' THEN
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
  WHERE s.id = p_target_section_id AND s.school_id = v_school_id;

  IF v_acad_year_id IS NULL THEN
    RAISE EXCEPTION 'Target section not found in school (use cross-school transfer across schools)' USING ERRCODE = 'P0002';
  END IF;

  UPDATE public.class_enrollments
  SET section_id = p_target_section_id,
      status = 'active',
      updated_at = now()
  WHERE student_id = p_student_id
    AND academic_year_id = v_acad_year_id;

  IF NOT FOUND THEN
    INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, school_id, status)
    VALUES (p_student_id, p_target_section_id, v_acad_year_id, v_school_id, 'active');
  END IF;

  INSERT INTO public.audit_logs (actor_id, actor_role, school_id, action, entity, entity_id, after_json)
  VALUES ((SELECT auth.uid()), v_role, v_school_id, 'TRANSFER_STUDENT', 'students', p_student_id::text,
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
  v_school_id uuid;
  v_target_ay uuid;
  v_promoted int := 0;
  v_held int := 0;
  v_preview jsonb;
BEGIN
  SELECT school_id INTO v_school_id FROM public.classes WHERE id = p_source_class_id;
  IF v_school_id IS NULL OR NOT (private.is_super_admin() OR private.is_school_admin(v_school_id)) THEN
    RAISE EXCEPTION 'Only School Admin or Super Admin can promote a class' USING ERRCODE = '42501';
  END IF;

  SELECT c.academic_year_id INTO v_target_ay
  FROM public.sections s
  JOIN public.classes c ON c.id = s.class_id
  WHERE s.id = p_target_section_id AND s.school_id = v_school_id;

  IF v_target_ay IS NULL THEN
    RAISE EXCEPTION 'Target section not found in school' USING ERRCODE = 'P0002';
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

  UPDATE public.class_enrollments ce
  SET status = 'detained', updated_at = now()
  FROM public.sections sec
  WHERE ce.section_id = sec.id
    AND sec.class_id = p_source_class_id
    AND ce.status = 'active'
    AND ce.student_id = ANY(p_hold_back_ids);
  GET DIAGNOSTICS v_held = ROW_COUNT;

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
  INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, school_id, roll_number, status)
  SELECT student_id, p_target_section_id, v_target_ay, v_school_id, roll_number, 'active'
  FROM promoted_rows
  ON CONFLICT (student_id, academic_year_id) DO UPDATE
    SET section_id = EXCLUDED.section_id, status = 'active', updated_at = now();
  GET DIAGNOSTICS v_promoted = ROW_COUNT;

  RETURN jsonb_build_object('dry_run', false, 'promoted_count', v_promoted, 'detained_count', v_held);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_cross_school_request(
  p_request_id uuid,
  p_decision text,
  p_note text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_role text := private.current_user_role();
  v_caller_school uuid := private.current_user_school_id();
  v_req record;
  v_mode text;
  v_ready_to_execute boolean := false;
  v_term_id uuid;
  v_ay_id uuid;
  v_stu record;
BEGIN
  IF p_decision NOT IN ('approve', 'reject', 'cancel') THEN
    RAISE EXCEPTION 'Invalid decision' USING ERRCODE = '22023';
  END IF;

  SELECT * INTO v_req FROM public.cross_school_requests WHERE id = p_request_id FOR UPDATE;
  IF v_req IS NULL THEN
    RAISE EXCEPTION 'Cross-school request not found' USING ERRCODE = 'P0002';
  END IF;
  IF v_req.status IN ('approved', 'rejected', 'cancelled') THEN
    RAISE EXCEPTION 'Request is already finalized (%)' , v_req.status USING ERRCODE = 'P0001';
  END IF;

  SELECT COALESCE(cross_school_approval_mode, 'either_or_super') INTO v_mode
  FROM public.institution_settings WHERE id = 1;

  IF p_decision = 'cancel' THEN
    IF v_req.requested_by <> v_uid AND NOT private.is_super_admin() THEN
      RAISE EXCEPTION 'Only requester or Super Admin can cancel' USING ERRCODE = '42501';
    END IF;
    UPDATE public.cross_school_requests
    SET status = 'cancelled', decision_note = COALESCE(p_note, decision_note), updated_at = now()
    WHERE id = p_request_id;
    RETURN jsonb_build_object('ok', true, 'status', 'cancelled');
  END IF;

  IF NOT private.is_super_admin() THEN
    IF private.is_blocked_by_maintenance(v_caller_school)
       OR NOT private.is_school_admin(v_caller_school)
       OR (v_caller_school <> v_req.source_school_id AND v_caller_school <> v_req.target_school_id) THEN
      RAISE EXCEPTION 'Not authorized to decide this cross-school request' USING ERRCODE = '42501';
    END IF;
  END IF;

  IF p_decision = 'reject' THEN
    UPDATE public.cross_school_requests
    SET status = 'rejected',
        super_admin_decided_by = CASE WHEN private.is_super_admin() THEN v_uid ELSE super_admin_decided_by END,
        super_admin_decided_at = CASE WHEN private.is_super_admin() THEN now() ELSE super_admin_decided_at END,
        decision_note = COALESCE(p_note, decision_note),
        updated_at = now()
    WHERE id = p_request_id;
    RETURN jsonb_build_object('ok', true, 'status', 'rejected');
  END IF;

  -- Record approval from the respective authority
  IF private.is_super_admin() THEN
    UPDATE public.cross_school_requests
    SET super_admin_decided_by = v_uid,
        super_admin_decided_at = now(),
        decision_note = COALESCE(p_note, decision_note),
        updated_at = now()
    WHERE id = p_request_id
    RETURNING * INTO v_req;
    v_ready_to_execute := true;
  ELSE
    IF v_mode = 'super_admin_only' THEN
      RAISE EXCEPTION 'College policy requires Super Admin approval for cross-school requests' USING ERRCODE = '42501';
    END IF;

    UPDATE public.cross_school_requests
    SET
      source_approved_by = CASE WHEN v_caller_school = source_school_id THEN v_uid ELSE source_approved_by END,
      source_approved_at = CASE WHEN v_caller_school = source_school_id THEN now() ELSE source_approved_at END,
      target_approved_by = CASE WHEN v_caller_school = target_school_id THEN v_uid ELSE target_approved_by END,
      target_approved_at = CASE WHEN v_caller_school = target_school_id THEN now() ELSE target_approved_at END,
      decision_note = COALESCE(p_note, decision_note),
      updated_at = now()
    WHERE id = p_request_id
    RETURNING * INTO v_req;

    IF v_req.source_approved_by IS NOT NULL AND v_req.target_approved_by IS NOT NULL THEN
      IF v_mode = 'both_school_admins' OR v_mode = 'either_or_super' THEN
        v_ready_to_execute := true;
      END IF;
    ELSE
      UPDATE public.cross_school_requests
      SET status = CASE
        WHEN v_req.source_approved_by IS NOT NULL THEN 'source_approved'
        WHEN v_req.target_approved_by IS NOT NULL THEN 'target_approved'
        ELSE status
      END
      WHERE id = p_request_id
      RETURNING * INTO v_req;
    END IF;
  END IF;

  IF NOT v_ready_to_execute THEN
    RETURN jsonb_build_object('ok', true, 'status', v_req.status, 'executed', false);
  END IF;

  -- Execute atomic cross-school state transition
  IF v_req.request_type = 'student_transfer' AND v_req.student_id IS NOT NULL THEN
    SELECT * INTO v_stu FROM public.students WHERE id = v_req.student_id;

    UPDATE public.class_enrollments
    SET status = 'transferred', updated_at = now()
    WHERE student_id = v_req.student_id AND status = 'active';

    UPDATE public.students
    SET school_id = v_req.target_school_id, updated_at = now()
    WHERE id = v_req.student_id;

    UPDATE public.profiles
    SET school_id = v_req.target_school_id, updated_at = now()
    WHERE id = v_stu.profile_id;

    UPDATE auth.users
    SET raw_app_meta_data = COALESCE(raw_app_meta_data, '{}'::jsonb) || jsonb_build_object('school_id', v_req.target_school_id)
    WHERE id = v_stu.profile_id;

    IF v_req.target_section_id IS NOT NULL THEN
      SELECT c.academic_year_id INTO v_ay_id
      FROM public.sections s JOIN public.classes c ON c.id = s.class_id
      WHERE s.id = v_req.target_section_id;

      IF v_ay_id IS NOT NULL THEN
        INSERT INTO public.class_enrollments (student_id, section_id, academic_year_id, school_id, status)
        VALUES (v_req.student_id, v_req.target_section_id, v_ay_id, v_req.target_school_id, 'active')
        ON CONFLICT (student_id, academic_year_id) DO UPDATE
          SET section_id = EXCLUDED.section_id, school_id = EXCLUDED.school_id, status = 'active', updated_at = now();
      END IF;
    END IF;
  ELSIF v_req.request_type = 'visiting_faculty' AND v_req.faculty_id IS NOT NULL AND v_req.target_subject_id IS NOT NULL AND v_req.target_section_id IS NOT NULL THEN
    v_term_id := COALESCE(v_req.term_id, (SELECT id FROM public.terms WHERE is_current = true ORDER BY start_date DESC LIMIT 1));
    INSERT INTO public.teaching_assignments (
      school_id, faculty_id, subject_id, section_id, term_id, is_cross_school, cross_school_request_id
    ) VALUES (
      v_req.target_school_id, v_req.faculty_id, v_req.target_subject_id, v_req.target_section_id, v_term_id, true, p_request_id
    );
  ELSIF v_req.request_type = 'open_elective' AND v_req.student_id IS NOT NULL AND v_req.target_subject_id IS NOT NULL THEN
    v_term_id := COALESCE(v_req.term_id, (SELECT id FROM public.terms WHERE is_current = true ORDER BY start_date DESC LIMIT 1));
    INSERT INTO public.course_registrations (
      school_id, student_id, term_id, subject_id, registration_type, status, approved_by, is_cross_school, cross_school_request_id
    ) VALUES (
      v_req.target_school_id, v_req.student_id, v_term_id, v_req.target_subject_id, 'elective', 'approved', v_uid, true, p_request_id
    );
  END IF;

  UPDATE public.cross_school_requests
  SET status = 'approved', executed_at = now(), updated_at = now()
  WHERE id = p_request_id;

  INSERT INTO public.audit_logs (actor_id, actor_role, school_id, action, entity, entity_id, after_json)
  VALUES (v_uid, v_role, v_req.source_school_id, 'EXECUTE_CROSS_SCHOOL', 'cross_school_requests', p_request_id::text,
          jsonb_build_object('request_type', v_req.request_type, 'source_school_id', v_req.source_school_id, 'target_school_id', v_req.target_school_id));

  RETURN jsonb_build_object('ok', true, 'status', 'approved', 'executed', true);
END;
$$;

-- =============================================================================
-- 4. ATTENDANCE, EXAMS, RESULT GATE, OMR & ECOSYSTEM RPCs
-- =============================================================================
DROP FUNCTION IF EXISTS public.save_attendance_batch(uuid, uuid, uuid, uuid, date, text, text, jsonb);
CREATE OR REPLACE FUNCTION public.save_attendance_batch(
  p_school_id uuid,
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
  v_existing_created timestamptz;
  v_edit_hours int := 24;
  v_can_override boolean := false;
  v_rec jsonb;
  v_stu_id uuid;
  v_status text;
  v_approved_leave boolean;
  v_threshold numeric(5,2);
  v_pct numeric(5,2);
  v_stu_profile uuid;
  v_subj_name text;
  v_saved_count int := 0;
BEGIN
  IF private.is_blocked_by_maintenance(p_school_id) THEN
    RAISE EXCEPTION 'Blocked by maintenance or suspension' USING ERRCODE = '42501';
  END IF;

  IF NOT (
    private.is_super_admin()
    OR private.is_school_admin(p_school_id)
    OR (v_role = 'faculty' AND (private.current_user_school_id() = p_school_id OR private.is_faculty_assigned_section(p_section_id, p_subject_id)))
  ) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  IF p_idempotency_key IS NOT NULL AND p_idempotency_key <> '' THEN
    SELECT id, created_at INTO v_session_id, v_existing_created
    FROM public.attendance_sessions
    WHERE school_id = p_school_id AND idempotency_key = p_idempotency_key
    LIMIT 1;
  END IF;

  IF v_session_id IS NULL THEN
    SELECT id, created_at INTO v_session_id, v_existing_created
    FROM public.attendance_sessions
    WHERE school_id = p_school_id
      AND section_id = p_section_id
      AND subject_id = p_subject_id
      AND session_date = p_session_date
    ORDER BY created_at DESC
    LIMIT 1;
  END IF;

  SELECT
    COALESCE(s.attendance_threshold_pct, ins.attendance_threshold_pct, 75.0),
    COALESCE(s.attendance_edit_window_hours, ins.attendance_edit_window_hours, 24)
  INTO v_threshold, v_edit_hours
  FROM public.schools s
  CROSS JOIN public.institution_settings ins
  WHERE s.id = p_school_id AND ins.id = 1;

  IF v_session_id IS NOT NULL THEN
    IF private.is_school_admin(p_school_id) OR private.is_super_admin() THEN
      v_can_override := true;
    ELSE
      SELECT EXISTS(
        SELECT 1 FROM public.faculty f
        JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
        WHERE f.profile_id = v_uid AND fp.can_manage_attendance_exceptions = true
      ) INTO v_can_override;
    END IF;

    IF NOT v_can_override AND v_existing_created + make_interval(hours => COALESCE(v_edit_hours, 24)) < now() THEN
      RAISE EXCEPTION 'Attendance edit window (%h) expired. Submit a correction request to School Admin.', COALESCE(v_edit_hours, 24)
        USING ERRCODE = 'P0001';
    END IF;

    UPDATE public.attendance_sessions
    SET topic_covered = COALESCE(NULLIF(trim(p_topic_covered), ''), topic_covered),
        updated_at = now()
    WHERE id = v_session_id;
  ELSE
    INSERT INTO public.attendance_sessions (
      school_id, section_id, subject_id, faculty_id, session_date, topic_covered, idempotency_key, is_finalized, client_created_at
    ) VALUES (
      p_school_id, p_section_id, p_subject_id, p_faculty_id, p_session_date, NULLIF(trim(p_topic_covered), ''), NULLIF(trim(p_idempotency_key), ''), true, now()
    )
    RETURNING id INTO v_session_id;
  END IF;

  SELECT name INTO v_subj_name FROM public.subjects WHERE id = p_subject_id;

  FOR v_rec IN SELECT * FROM jsonb_array_elements(p_records)
  LOOP
    v_stu_id := (v_rec->>'student_id')::uuid;
    v_status := v_rec->>'status';

    SELECT profile_id INTO v_stu_profile FROM public.students WHERE id = v_stu_id;
    SELECT EXISTS(
      SELECT 1 FROM public.leave_requests lr
      WHERE lr.applicant_id = v_stu_profile
        AND lr.status = 'approved'
        AND p_session_date BETWEEN lr.start_date AND lr.end_date
    ) INTO v_approved_leave;

    IF v_approved_leave AND v_status = 'absent' THEN
      v_status := 'excused';
    END IF;

    INSERT INTO public.attendance_records (
      session_id, student_id, school_id, status, remarks, marked_by, client_updated_at
    ) VALUES (
      v_session_id, v_stu_id, p_school_id, v_status, v_rec->>'remarks', v_uid, now()
    )
    ON CONFLICT (session_id, student_id) DO UPDATE
      SET status = EXCLUDED.status,
          remarks = EXCLUDED.remarks,
          marked_by = EXCLUDED.marked_by,
          updated_at = now();

    INSERT INTO public.attendance_summary (school_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    SELECT
      p_school_id,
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

    IF v_stu_profile IS NOT NULL AND v_pct < COALESCE(v_threshold, 75.0) THEN
      INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
      VALUES (
        p_school_id, v_stu_profile, 'attendance',
        format('Attendance shortage alert: %s', COALESCE(v_subj_name, 'Subject')),
        format('Your attendance dropped to %s%% (required: %s%%).', v_pct, COALESCE(v_threshold, 75.0)),
        jsonb_build_object('subject_id', p_subject_id, 'percentage', v_pct)
      );
      INSERT INTO public.domain_events (school_id, event_type, payload_json, status, processed_at)
      VALUES (p_school_id, 'attendance.shortage', jsonb_build_object('student_id', v_stu_id, 'subject_id', p_subject_id, 'percentage', v_pct), 'processed', now());
    END IF;

    v_saved_count := v_saved_count + 1;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'session_id', v_session_id, 'saved_count', v_saved_count);
END;
$$;

CREATE OR REPLACE FUNCTION public.request_attendance_correction(p_record_id uuid, p_new_status text, p_reason text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_rec record;
  v_corr_id uuid;
BEGIN
  SELECT * INTO v_rec FROM public.attendance_records WHERE id = p_record_id;
  IF v_rec IS NULL THEN RAISE EXCEPTION 'Attendance record not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_rec.school_id)
     OR NOT (private.is_super_admin() OR private.is_school_admin(v_rec.school_id) OR (private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_rec.school_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.attendance_corrections (school_id, record_id, requested_by, old_status, new_status, reason, status)
  VALUES (v_rec.school_id, p_record_id, v_uid, v_rec.status, p_new_status, trim(p_reason), 'pending')
  RETURNING id INTO v_corr_id;

  INSERT INTO public.domain_events (school_id, event_type, payload_json)
  VALUES (v_rec.school_id, 'attendance.correction_requested', jsonb_build_object('correction_id', v_corr_id, 'record_id', p_record_id));

  RETURN jsonb_build_object('ok', true, 'correction_id', v_corr_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_attendance_correction(p_correction_id uuid, p_decision text, p_comment text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_corr record;
  v_rec record;
  v_sess record;
  v_can boolean := false;
BEGIN
  SELECT * INTO v_corr FROM public.attendance_corrections WHERE id = p_correction_id;
  IF v_corr IS NULL THEN RAISE EXCEPTION 'Correction request not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_corr.school_id) THEN RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501'; END IF;

  IF private.is_school_admin(v_corr.school_id) OR private.is_super_admin() THEN
    v_can := true;
  ELSIF private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_corr.school_id THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f
      JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND fp.can_manage_attendance_exceptions = true
    ) INTO v_can;
  END IF;
  IF NOT v_can THEN RAISE EXCEPTION 'Not authorized' USING ERRCODE = '42501'; END IF;

  UPDATE public.attendance_corrections
  SET status = p_decision, reviewed_by = v_uid, review_comment = p_comment, reviewed_at = now()
  WHERE id = p_correction_id;

  IF p_decision = 'approved' THEN
    UPDATE public.attendance_records SET status = v_corr.new_status, updated_at = now()
    WHERE id = v_corr.record_id RETURNING * INTO v_rec;
    SELECT * INTO v_sess FROM public.attendance_sessions WHERE id = v_rec.session_id;

    INSERT INTO public.attendance_summary (school_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    SELECT
      v_rec.school_id, v_rec.student_id, v_sess.subject_id,
      COUNT(*)::int,
      COUNT(*) FILTER (WHERE ar.status = 'present')::int,
      COUNT(*) FILTER (WHERE ar.status = 'late')::int,
      COUNT(*) FILTER (WHERE ar.status = 'excused')::int,
      ROUND(CASE WHEN COUNT(*) = 0 THEN 0 ELSE (COUNT(*) FILTER (WHERE ar.status IN ('present','late','excused'))::numeric * 100.0 / COUNT(*)) END, 2)
    FROM public.attendance_records ar
    JOIN public.attendance_sessions ases ON ases.id = ar.session_id
    WHERE ar.student_id = v_rec.student_id AND ases.subject_id = v_sess.subject_id
    ON CONFLICT (student_id, subject_id) DO UPDATE
      SET total_sessions = EXCLUDED.total_sessions, present_count = EXCLUDED.present_count,
          late_count = EXCLUDED.late_count, excused_count = EXCLUDED.excused_count,
          percentage = EXCLUDED.percentage, updated_at = now();
  END IF;

  INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
  VALUES (
    v_corr.school_id, v_corr.requested_by, 'attendance',
    format('Attendance correction %s', p_decision),
    COALESCE(p_comment, format('Status updated to %s.', v_corr.new_status)),
    jsonb_build_object('correction_id', p_correction_id, 'decision', p_decision)
  );
  RETURN jsonb_build_object('ok', true, 'decision', p_decision);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_leave(p_request_id uuid, p_decision text, p_remarks text DEFAULT NULL)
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
  IF p_decision NOT IN ('approved', 'rejected') THEN RAISE EXCEPTION 'Decision must be approved or rejected' USING ERRCODE = '22023'; END IF;
  SELECT * INTO v_req FROM public.leave_requests WHERE id = p_request_id;
  IF v_req IS NULL THEN RAISE EXCEPTION 'Leave request not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_req.school_id) THEN RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501'; END IF;

  IF private.is_school_admin(v_req.school_id) OR private.is_super_admin() THEN
    v_can_approve := true;
  ELSIF v_role = 'faculty' AND v_req.school_id = private.current_user_school_id() AND v_req.applicant_role = 'student' THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND fp.can_approve_leave = true
    ) INTO v_can_approve;
  END IF;
  IF NOT v_can_approve THEN RAISE EXCEPTION 'Not authorized' USING ERRCODE = '42501'; END IF;

  UPDATE public.leave_requests
  SET status = p_decision, reviewed_by = v_uid, review_remarks = p_remarks, reviewed_at = now(), updated_at = now()
  WHERE id = p_request_id;

  INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
  VALUES (
    v_req.school_id, v_req.applicant_id, 'leave',
    format('Leave request %s', p_decision),
    format('Your %s leave (%s to %s) was %s.', v_req.leave_type, v_req.start_date, v_req.end_date, p_decision),
    jsonb_build_object('leave_request_id', p_request_id, 'status', p_decision)
  );
  RETURN jsonb_build_object('ok', true, 'status', p_decision);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_marks(p_exam_subject_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_es record;
BEGIN
  SELECT * INTO v_es FROM public.exam_subjects WHERE id = p_exam_subject_id;
  IF v_es IS NULL OR private.is_blocked_by_maintenance(v_es.school_id) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF NOT (
    private.is_super_admin()
    OR private.is_school_admin(v_es.school_id)
    OR (private.current_user_role() = 'faculty' AND (private.current_user_school_id() = v_es.school_id OR private.is_faculty_assigned_section(v_es.section_id, v_es.subject_id)))
  ) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.exam_marks
  SET status = 'submitted', return_comment = NULL, updated_at = now()
  WHERE exam_subject_id = p_exam_subject_id AND status = 'draft';

  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.validate_marks(p_exam_subject_id uuid, p_action text, p_comment text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_school_id uuid;
  v_can boolean := false;
BEGIN
  SELECT school_id INTO v_school_id FROM public.exam_subjects WHERE id = p_exam_subject_id;
  IF v_school_id IS NULL OR private.is_blocked_by_maintenance(v_school_id) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  IF private.is_school_admin(v_school_id) OR private.is_super_admin() THEN
    v_can := true;
  ELSIF private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_school_id THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND (fp.can_manage_exams = true OR fp.can_publish_results = true OR fp.is_exam_controller = true OR fp.is_hod = true)
    ) INTO v_can;
  END IF;
  IF NOT v_can THEN RAISE EXCEPTION 'Not authorized to validate marks' USING ERRCODE = '42501'; END IF;

  IF p_action = 'approve' THEN
    UPDATE public.exam_marks
    SET status = 'validated', validated_by = v_uid, validated_at = now(), return_comment = NULL, updated_at = now()
    WHERE exam_subject_id = p_exam_subject_id AND status IN ('draft', 'submitted');
  ELSIF p_action = 'return' THEN
    UPDATE public.exam_marks
    SET status = 'draft', return_comment = COALESCE(NULLIF(trim(p_comment), ''), 'Returned for correction'), updated_at = now()
    WHERE exam_subject_id = p_exam_subject_id AND status IN ('submitted', 'validated');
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
  v_require_sa boolean := false;
  v_stu record;
  v_result_id uuid;
  v_pct numeric(5,2);
  v_grade text;
  v_gpa numeric(4,2);
  v_cgpa numeric(4,2);
  v_verdict text;
  v_count int := 0;
BEGIN
  SELECT * INTO v_exam FROM public.exams WHERE id = p_exam_id;
  IF v_exam IS NULL THEN RAISE EXCEPTION 'Exam not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_exam.school_id) THEN RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501'; END IF;

  IF private.is_school_admin(v_exam.school_id) OR private.is_super_admin() THEN
    v_can := true;
  ELSIF private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_exam.school_id THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND (fp.can_publish_results = true OR fp.is_exam_controller = true)
    ) INTO v_can;
  END IF;
  IF NOT v_can THEN RAISE EXCEPTION 'Not authorized to publish exam results' USING ERRCODE = '42501'; END IF;

  SELECT COALESCE(require_super_admin_result_approval, false) INTO v_require_sa
  FROM public.institution_settings WHERE id = 1;

  IF v_require_sa AND NOT private.is_super_admin() AND v_exam.super_admin_approved_by IS NULL THEN
    UPDATE public.exams SET status = 'pending_super_admin', updated_at = now() WHERE id = p_exam_id;
    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
    SELECT v_exam.school_id, p.id, 'results',
           format('Final result approval needed: %s', v_exam.name),
           'School Admin has requested final Chairperson sign-off before publishing results.',
           jsonb_build_object('exam_id', p_exam_id)
    FROM public.profiles p WHERE p.role = 'super_admin' AND p.deleted_at IS NULL;

    RETURN jsonb_build_object('ok', true, 'status', 'pending_super_admin', 'awaiting_super_admin', true);
  END IF;

  UPDATE public.exam_marks em
  SET status = 'published',
      validated_by = COALESCE(validated_by, v_uid),
      validated_at = COALESCE(validated_at, now()),
      updated_at = now()
  FROM public.exam_subjects es
  WHERE em.exam_subject_id = es.id AND es.exam_id = p_exam_id;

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
      WHEN NOT v_stu.all_passed THEN 'F'
      WHEN v_pct >= 90 THEN 'O' WHEN v_pct >= 80 THEN 'A+' WHEN v_pct >= 70 THEN 'A'
      WHEN v_pct >= 60 THEN 'B+' WHEN v_pct >= 50 THEN 'B' WHEN v_pct >= 40 THEN 'C' ELSE 'F'
    END;
    v_gpa := CASE
      WHEN NOT v_stu.all_passed THEN 0.0
      WHEN v_pct >= 90 THEN 10.0 WHEN v_pct >= 80 THEN 9.0 WHEN v_pct >= 70 THEN 8.0
      WHEN v_pct >= 60 THEN 7.0 WHEN v_pct >= 50 THEN 6.0 WHEN v_pct >= 40 THEN 5.0 ELSE 0.0
    END;
    v_verdict := CASE WHEN v_stu.all_absent THEN 'absent' WHEN v_stu.all_passed THEN 'pass' ELSE 'fail' END;

    SELECT ROUND(AVG(r_prev.sgpa), 2) INTO v_cgpa
    FROM public.results r_prev WHERE r_prev.student_id = v_stu.student_id AND r_prev.exam_id <> p_exam_id;
    v_cgpa := COALESCE(ROUND((COALESCE(v_cgpa, v_gpa) + v_gpa) / CASE WHEN v_cgpa IS NULL THEN 1.0 ELSE 2.0 END, 2), v_gpa);

    INSERT INTO public.results (
      school_id, exam_id, term_id, student_id, version, total_marks, max_total, percentage, grade, sgpa, cgpa, verdict, published_at
    ) VALUES (
      v_exam.school_id, p_exam_id, v_exam.term_id, v_stu.student_id, 1,
      v_stu.total_obt, v_stu.total_max, v_pct, v_grade, v_gpa, v_cgpa, v_verdict, now()
    )
    ON CONFLICT (exam_id, student_id, version) DO UPDATE
      SET total_marks = EXCLUDED.total_marks, max_total = EXCLUDED.max_total, percentage = EXCLUDED.percentage,
          grade = EXCLUDED.grade, sgpa = EXCLUDED.sgpa, cgpa = EXCLUDED.cgpa, verdict = EXCLUDED.verdict, published_at = now()
    RETURNING id INTO v_result_id;

    DELETE FROM public.result_subjects WHERE result_id = v_result_id;
    INSERT INTO public.result_subjects (school_id, result_id, exam_subject_id, subject_id, marks_obtained, max_marks, pass_marks, grade, grade_points, is_absent, passed)
    SELECT
      v_exam.school_id, v_result_id, es.id, es.subject_id, em.marks_obtained, es.max_marks, es.pass_marks,
      CASE
        WHEN em.is_absent THEN 'AB'
        WHEN COALESCE(em.marks_obtained,0) < es.pass_marks THEN 'F'
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 90 THEN 'O'
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 80 THEN 'A+'
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 70 THEN 'A'
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 60 THEN 'B+'
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 50 THEN 'B'
        ELSE 'C'
      END,
      CASE
        WHEN em.is_absent OR COALESCE(em.marks_obtained,0) < es.pass_marks THEN 0.0
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 90 THEN 10.0
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 80 THEN 9.0
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 70 THEN 8.0
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 60 THEN 7.0
        WHEN (COALESCE(em.marks_obtained,0) * 100.0 / NULLIF(es.max_marks, 0)) >= 50 THEN 6.0
        ELSE 5.0
      END,
      em.is_absent, (NOT em.is_absent AND COALESCE(em.marks_obtained,0) >= es.pass_marks)
    FROM public.exam_marks em JOIN public.exam_subjects es ON es.id = em.exam_subject_id
    WHERE es.exam_id = p_exam_id AND em.student_id = v_stu.student_id;

    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
    VALUES (
      v_exam.school_id, v_stu.profile_id, 'results',
      format('Results published: %s', v_exam.name),
      format('Your score is %s / %s (%s%%, %s).', v_stu.total_obt, v_stu.total_max, v_pct, upper(v_verdict)),
      jsonb_build_object('exam_id', p_exam_id, 'result_id', v_result_id)
    );
    v_count := v_count + 1;
  END LOOP;

  WITH ranked AS (
    SELECT id, DENSE_RANK() OVER (ORDER BY percentage DESC, total_marks DESC) AS rnk
    FROM public.results WHERE exam_id = p_exam_id AND verdict = 'pass'
  )
  UPDATE public.results r SET rank_in_class = ranked.rnk FROM ranked WHERE r.id = ranked.id;

  UPDATE public.exams
  SET is_published = true,
      status = 'published',
      published_at = now(),
      super_admin_approved_by = CASE WHEN private.is_super_admin() THEN v_uid ELSE super_admin_approved_by END,
      super_admin_approved_at = CASE WHEN private.is_super_admin() THEN now() ELSE super_admin_approved_at END,
      updated_at = now()
  WHERE id = p_exam_id;

  RETURN jsonb_build_object('ok', true, 'published_results', v_count);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_revaluation_request(p_exam_subject_id uuid, p_reason text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_stu_id uuid := private.current_user_student_id();
  v_mark record;
  v_req_id uuid;
BEGIN
  IF v_stu_id IS NULL THEN RAISE EXCEPTION 'Student profile required' USING ERRCODE = '42501'; END IF;
  SELECT em.* INTO v_mark FROM public.exam_marks em WHERE em.exam_subject_id = p_exam_subject_id AND em.student_id = v_stu_id;
  IF v_mark IS NULL OR v_mark.status <> 'published' THEN RAISE EXCEPTION 'Published marks required for revaluation' USING ERRCODE = 'P0001'; END IF;
  IF private.is_blocked_by_maintenance(v_mark.school_id) THEN RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501'; END IF;

  INSERT INTO public.revaluation_requests (school_id, exam_subject_id, student_id, reason, status, old_marks)
  VALUES (v_mark.school_id, p_exam_subject_id, v_stu_id, trim(p_reason), 'pending', v_mark.marks_obtained)
  RETURNING id INTO v_req_id;

  RETURN jsonb_build_object('ok', true, 'request_id', v_req_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_revaluation(p_request_id uuid, p_decision text, p_new_marks numeric DEFAULT NULL, p_comment text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_req record;
  v_es record;
  v_stu_profile uuid;
BEGIN
  SELECT * INTO v_req FROM public.revaluation_requests WHERE id = p_request_id;
  IF v_req IS NULL THEN RAISE EXCEPTION 'Revaluation request not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_req.school_id) OR NOT (private.is_school_admin(v_req.school_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT * INTO v_es FROM public.exam_subjects WHERE id = v_req.exam_subject_id;
  SELECT profile_id INTO v_stu_profile FROM public.students WHERE id = v_req.student_id;

  UPDATE public.revaluation_requests
  SET status = p_decision, new_marks = COALESCE(p_new_marks, old_marks), decided_by = v_uid, decision_comment = p_comment, decided_at = now()
  WHERE id = p_request_id;

  IF p_decision = 'approved' AND p_new_marks IS NOT NULL THEN
    UPDATE public.exam_marks
    SET marks_obtained = p_new_marks, edit_reason = COALESCE(NULLIF(trim(p_comment), ''), 'Revaluation adjustment'), updated_at = now()
    WHERE exam_subject_id = v_req.exam_subject_id AND student_id = v_req.student_id;
    PERFORM public.publish_exam(v_es.exam_id);
  END IF;

  IF v_stu_profile IS NOT NULL THEN
    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
    VALUES (
      v_req.school_id, v_stu_profile, 'results',
      format('Revaluation %s', p_decision),
      COALESCE(p_comment, format('Updated marks: %s', COALESCE(p_new_marks, v_req.old_marks))),
      jsonb_build_object('request_id', p_request_id, 'decision', p_decision)
    );
  END IF;

  RETURN jsonb_build_object('ok', true, 'decision', p_decision);
END;
$$;

-- =============================================================================
-- 5. OMR SCANNING & EVALUATION RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.accept_omr_scans(p_omr_exam_id uuid, p_scan_ids uuid[] DEFAULT NULL)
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
  IF v_omr_exam IS NULL THEN RAISE EXCEPTION 'OMR exam not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_omr_exam.school_id)
     OR NOT (private.is_super_admin() OR private.is_school_admin(v_omr_exam.school_id) OR (private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_omr_exam.school_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT omr_auto_validate INTO v_auto_val FROM public.schools WHERE id = v_omr_exam.school_id;

  FOR v_scan IN
    SELECT s.* FROM public.omr_scans s
    WHERE s.omr_exam_id = p_omr_exam_id
      AND s.student_id IS NOT NULL
      AND s.status IN ('matched', 'processed', 'verified')
      AND (p_scan_ids IS NULL OR s.id = ANY(p_scan_ids))
  LOOP
    INSERT INTO public.exam_marks (
      exam_subject_id, student_id, school_id, marks_obtained, is_absent, source, omr_scan_id, status, entered_by
    ) VALUES (
      v_omr_exam.exam_subject_id, v_scan.student_id, v_omr_exam.school_id, COALESCE(v_scan.score, 0), false,
      'omr', v_scan.id, CASE WHEN v_auto_val THEN 'validated' ELSE 'draft' END, v_uid
    )
    ON CONFLICT (exam_subject_id, student_id) DO UPDATE
      SET marks_obtained = EXCLUDED.marks_obtained, source = 'omr', omr_scan_id = EXCLUDED.omr_scan_id,
          status = CASE WHEN v_auto_val THEN 'validated' ELSE 'draft' END, entered_by = EXCLUDED.entered_by, updated_at = now();

    UPDATE public.omr_scans SET status = 'approved', updated_at = now() WHERE id = v_scan.id;
    UPDATE public.omr_results SET pushed_to_marks = true WHERE scan_id = v_scan.id;
    v_count := v_count + 1;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'pushed_count', v_count);
END;
$$;

CREATE OR REPLACE FUNCTION public.reassign_omr_scan(p_scan_id uuid, p_student_id uuid)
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
  IF v_scan IS NULL THEN RAISE EXCEPTION 'OMR scan not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_scan.school_id)
     OR NOT (private.is_super_admin() OR private.is_school_admin(v_scan.school_id) OR (private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_scan.school_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT pin_number INTO v_pin FROM public.students WHERE id = p_student_id;
  IF v_pin IS NULL THEN RAISE EXCEPTION 'Student not found' USING ERRCODE = 'P0002'; END IF;

  UPDATE public.omr_scans SET student_id = p_student_id, detected_pin = v_pin, status = 'matched', updated_at = now() WHERE id = p_scan_id;

  IF v_scan.omr_exam_id IS NOT NULL THEN
    INSERT INTO public.omr_results (school_id, scan_id, omr_exam_id, student_id, total_score, per_question_json)
    VALUES (v_scan.school_id, p_scan_id, v_scan.omr_exam_id, p_student_id, COALESCE(v_scan.score, 0), COALESCE(v_scan.responses_json, '{}'::jsonb))
    ON CONFLICT (omr_exam_id, student_id) DO UPDATE
      SET scan_id = EXCLUDED.scan_id, total_score = EXCLUDED.total_score, per_question_json = EXCLUDED.per_question_json;
  END IF;

  RETURN jsonb_build_object('ok', true, 'scan_id', p_scan_id, 'student_id', p_student_id, 'pin', v_pin);
END;
$$;

CREATE OR REPLACE FUNCTION public.discard_omr_scan(p_scan_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_scan record;
BEGIN
  SELECT * INTO v_scan FROM public.omr_scans WHERE id = p_scan_id;
  IF v_scan IS NULL THEN RAISE EXCEPTION 'Scan not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_scan.school_id)
     OR NOT (private.is_super_admin() OR private.is_school_admin(v_scan.school_id) OR (private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_scan.school_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  DELETE FROM public.omr_results WHERE scan_id = p_scan_id;
  DELETE FROM public.omr_scans WHERE id = p_scan_id;
  RETURN jsonb_build_object('ok', true, 'discarded', p_scan_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.recompute_omr_scores(p_omr_exam_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_exam record;
  v_scan record;
  v_pos numeric;
  v_neg numeric;
  v_unm numeric;
  v_mul numeric;
  v_set_key jsonb;
  v_qkey text;
  v_resp jsonb;
  v_marked jsonb;
  v_correct_ans text;
  v_score numeric;
  v_corr_cnt int;
  v_err_cnt int;
  v_blank_cnt int;
  v_mul_cnt int;
  v_updated int := 0;
BEGIN
  SELECT * INTO v_exam FROM public.omr_exams WHERE id = p_omr_exam_id;
  IF v_exam IS NULL THEN RAISE EXCEPTION 'OMR exam not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_exam.school_id)
     OR NOT (private.is_super_admin() OR private.is_school_admin(v_exam.school_id) OR (private.current_user_role() = 'faculty' AND private.current_user_school_id() = v_exam.school_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_pos := COALESCE((v_exam.marking_scheme_json->>'correct')::numeric, 1.0);
  v_neg := COALESCE((v_exam.marking_scheme_json->>'wrong')::numeric, 0.0);
  v_unm := COALESCE((v_exam.marking_scheme_json->>'unmarked')::numeric, 0.0);
  v_mul := COALESCE((v_exam.marking_scheme_json->>'multi')::numeric, v_neg);

  FOR v_scan IN SELECT * FROM public.omr_scans WHERE omr_exam_id = p_omr_exam_id
  LOOP
    v_set_key := COALESCE(v_exam.answer_keys_json -> COALESCE(v_scan.detected_set, 'A'), v_exam.answer_keys_json -> 'A', '{}'::jsonb);
    v_score := 0; v_corr_cnt := 0; v_err_cnt := 0; v_blank_cnt := 0; v_mul_cnt := 0;

    FOR v_qkey, v_resp IN SELECT key, value FROM jsonb_each(COALESCE(v_scan.responses_json, '{}'::jsonb))
    LOOP
      v_correct_ans := upper(COALESCE(v_set_key ->> v_qkey, ''));
      v_marked := COALESCE(v_resp -> 'marked', '[]'::jsonb);
      IF jsonb_array_length(v_marked) = 0 THEN
        v_score := v_score + v_unm; v_blank_cnt := v_blank_cnt + 1;
      ELSIF jsonb_array_length(v_marked) > 1 THEN
        v_score := v_score + v_mul; v_mul_cnt := v_mul_cnt + 1;
      ELSIF v_correct_ans <> '' AND upper(v_marked ->> 0) = v_correct_ans THEN
        v_score := v_score + v_pos; v_corr_cnt := v_corr_cnt + 1;
      ELSIF v_correct_ans <> '' THEN
        v_score := v_score + v_neg; v_err_cnt := v_err_cnt + 1;
      END IF;
    END LOOP;

    v_score := ROUND(v_score, 2);
    UPDATE public.omr_scans SET score = v_score, updated_at = now() WHERE id = v_scan.id;
    UPDATE public.omr_results
    SET total_score = v_score, correct_count = v_corr_cnt, incorrect_count = v_err_cnt,
        unmarked_count = v_blank_cnt, multi_count = v_mul_cnt
    WHERE scan_id = v_scan.id;
    v_updated := v_updated + 1;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'recomputed_count', v_updated);
END;
$$;

-- =============================================================================
-- 6. FEES, CERTIFICATES, PUBLIC ADMISSIONS, LMS & ECOSYSTEM RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.record_fee_payment(
  p_allocation_id uuid, p_amount_paid numeric, p_payment_mode text DEFAULT 'cash',
  p_transaction_ref text DEFAULT NULL, p_remarks text DEFAULT NULL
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
  IF v_alloc IS NULL THEN RAISE EXCEPTION 'Fee allocation not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_alloc.school_id) OR NOT (private.is_school_admin(v_alloc.school_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_receipt := 'REC-' || to_char(now(), 'YYYYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
  INSERT INTO public.fee_payments (fee_allocation_id, school_id, receipt_number, amount_paid, payment_mode, transaction_ref, collected_by, remarks)
  VALUES (p_allocation_id, v_alloc.school_id, v_receipt, p_amount_paid, p_payment_mode, p_transaction_ref, v_uid, p_remarks)
  RETURNING id INTO v_payment_id;

  v_new_paid := v_alloc.paid_amount + p_amount_paid;
  v_net_due := GREATEST(0, v_alloc.assigned_amount - v_alloc.discount_amount);
  v_new_status := CASE WHEN v_new_paid >= v_net_due THEN 'paid' WHEN v_new_paid > 0 THEN 'partial' ELSE 'unpaid' END;

  UPDATE public.fee_allocations SET paid_amount = v_new_paid, status = v_new_status, updated_at = now() WHERE id = p_allocation_id;

  SELECT profile_id INTO v_stu_profile FROM public.students WHERE id = v_alloc.student_id;
  IF v_stu_profile IS NOT NULL THEN
    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
    VALUES (
      v_alloc.school_id, v_stu_profile, 'fees', 'Fee payment recorded',
      format('Payment of Rs %s recorded (Receipt %s). Status: %s.', p_amount_paid, v_receipt, upper(v_new_status)),
      jsonb_build_object('payment_id', v_payment_id, 'receipt_number', v_receipt)
    );
  END IF;

  RETURN jsonb_build_object('ok', true, 'payment_id', v_payment_id, 'receipt_number', v_receipt, 'status', v_new_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_online_fee_payment(
  p_allocation_id uuid, p_amount numeric, p_payment_mode text DEFAULT 'upi', p_gateway_ref text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_stu_id uuid := (SELECT private.current_user_student_id());
  v_alloc record;
  v_balance numeric(10,2);
  v_new_paid numeric(10,2);
  v_net_due numeric(10,2);
  v_new_status text;
  v_receipt text;
  v_pid uuid;
BEGIN
  SELECT * INTO v_alloc FROM public.fee_allocations WHERE id = p_allocation_id;
  IF v_alloc IS NULL OR v_alloc.student_id <> v_stu_id THEN
    RAISE EXCEPTION 'Fee allocation not found for student' USING ERRCODE = '42501';
  END IF;
  IF private.is_blocked_by_maintenance(v_alloc.school_id) THEN RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501'; END IF;

  v_net_due := GREATEST(0, v_alloc.assigned_amount - v_alloc.discount_amount);
  v_balance := GREATEST(0, v_net_due - v_alloc.paid_amount);
  IF p_amount <= 0 OR p_amount > v_balance THEN
    RAISE EXCEPTION 'Amount must be between 1 and current balance (%)' , v_balance USING ERRCODE = 'P0001';
  END IF;

  v_receipt := 'ONL-' || to_char(now(), 'YYYYMMDD') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
  INSERT INTO public.fee_payments (fee_allocation_id, school_id, receipt_number, amount_paid, payment_mode, transaction_ref, collected_by, remarks)
  VALUES (
    p_allocation_id, v_alloc.school_id, v_receipt, p_amount,
    CASE WHEN p_payment_mode IN ('upi','netbanking','card','online') THEN p_payment_mode ELSE 'online' END,
    COALESCE(NULLIF(trim(p_gateway_ref), ''), v_receipt), (SELECT auth.uid()), 'Self-service student online portal payment'
  ) RETURNING id INTO v_pid;

  v_new_paid := v_alloc.paid_amount + p_amount;
  v_new_status := CASE WHEN v_new_paid >= v_net_due THEN 'paid' WHEN v_new_paid > 0 THEN 'partial' ELSE 'unpaid' END;
  UPDATE public.fee_allocations SET paid_amount = v_new_paid, status = v_new_status, updated_at = now() WHERE id = p_allocation_id;

  INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
  VALUES (
    v_alloc.school_id, (SELECT auth.uid()), 'fees', 'Online fee payment confirmed',
    format('Receipt %s issued for Rs %s. Status: %s.', v_receipt, p_amount, upper(v_new_status)),
    jsonb_build_object('payment_id', v_pid, 'receipt_number', v_receipt)
  );
  RETURN jsonb_build_object('ok', true, 'payment_id', v_pid, 'receipt_number', v_receipt, 'status', v_new_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.issue_certificate(p_template_id uuid, p_student_id uuid)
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
  IF v_tpl IS NULL OR v_stu IS NULL OR (v_tpl.school_id IS NOT NULL AND v_tpl.school_id <> v_stu.school_id) THEN
    RAISE EXCEPTION 'Template or student mismatch' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_stu.school_id) OR NOT (private.is_school_admin(v_stu.school_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_cert_no := 'CERT-' || to_char(now(), 'YYYY') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
  v_token := replace(gen_random_uuid()::text, '-', '') || substr(md5(random()::text), 1, 8);

  INSERT INTO public.issued_certificates (template_id, student_id, school_id, certificate_number, verification_token, issued_by)
  VALUES (p_template_id, p_student_id, v_stu.school_id, v_cert_no, v_token, v_uid)
  RETURNING id INTO v_cert_id;

  INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
  VALUES (
    v_stu.school_id, v_stu.profile_id, 'certificates',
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
  IF v_clean = '' THEN RETURN jsonb_build_object('found', false); END IF;

  SELECT
    ic.certificate_number, ic.verification_token, ic.issue_date, ic.is_revoked,
    ct.name AS template_name, ct.template_type,
    pr.full_name AS student_name, st.pin_number,
    sch.name AS school_name, sch.code AS school_code,
    ins.name AS institution_name
  INTO v_row
  FROM public.issued_certificates ic
  JOIN public.certificate_templates ct ON ct.id = ic.template_id
  JOIN public.students st ON st.id = ic.student_id
  JOIN public.profiles pr ON pr.id = st.profile_id
  JOIN public.schools sch ON sch.id = ic.school_id
  CROSS JOIN public.institution ins
  WHERE ins.id = 1
    AND (ic.verification_token = v_clean OR upper(ic.certificate_number) = upper(v_clean))
  LIMIT 1;

  IF v_row IS NULL THEN RETURN jsonb_build_object('found', false); END IF;

  RETURN jsonb_build_object(
    'found', true,
    'valid', (NOT v_row.is_revoked),
    'is_revoked', v_row.is_revoked,
    'certificate_number', v_row.certificate_number,
    'template_name', v_row.template_name,
    'template_type', v_row.template_type,
    'student_name', v_row.student_name,
    'pin_number', v_row.pin_number,
    'institution_name', v_row.institution_name,
    'school_name', v_row.school_name,
    'school_code', v_row.school_code,
    'issue_date', v_row.issue_date
  );
END;
$$;

-- Public Admissions (no college code required: browses schools & programs of the fixed institution)
CREATE OR REPLACE FUNCTION public.list_public_admission_programs(p_school_code text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_inst record;
  v_global_maint boolean := false;
  v_schools jsonb;
  v_programs jsonb;
BEGIN
  SELECT name, short_code INTO v_inst FROM public.institution WHERE id = 1;
  SELECT COALESCE(maintenance_enabled, false) INTO v_global_maint FROM public.institution_settings WHERE id = 1;
  IF v_global_maint THEN
    RETURN jsonb_build_object('ok', false, 'error', 'Admissions portal is undergoing maintenance');
  END IF;

  SELECT COALESCE(jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name, 'code', s.code) ORDER BY s.name), '[]'::jsonb)
  INTO v_schools
  FROM public.schools s
  WHERE s.deleted_at IS NULL AND s.status = 'active' AND s.admissions_enabled = true AND s.maintenance_enabled = false
    AND (p_school_code IS NULL OR trim(p_school_code) = '' OR lower(s.code) = lower(trim(p_school_code)));

  SELECT COALESCE(jsonb_agg(jsonb_build_object(
    'id', p.id, 'school_id', p.school_id, 'school_name', s.name, 'school_code', s.code,
    'name', p.name, 'code', p.code, 'duration_years', p.duration_years, 'total_semesters', p.total_semesters
  ) ORDER BY s.name, p.name), '[]'::jsonb)
  INTO v_programs
  FROM public.programs p
  JOIN public.schools s ON s.id = p.school_id
  WHERE s.deleted_at IS NULL AND s.status = 'active' AND s.admissions_enabled = true AND s.maintenance_enabled = false
    AND (p_school_code IS NULL OR trim(p_school_code) = '' OR lower(s.code) = lower(trim(p_school_code)));

  RETURN jsonb_build_object(
    'ok', true,
    'institution', jsonb_build_object('name', v_inst.name, 'short_code', v_inst.short_code),
    'schools', v_schools,
    'programs', v_programs
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_public_admission(
  p_school_id uuid, p_program_id uuid, p_applicant_name text, p_email text, p_phone text,
  p_dob date DEFAULT NULL, p_guardian_name text DEFAULT NULL, p_guardian_phone text DEFAULT NULL,
  p_previous_institution text DEFAULT NULL, p_qualifying_exam_pct numeric DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_sch record;
  v_global_maint boolean := false;
  v_app_no text;
  v_id uuid;
BEGIN
  SELECT COALESCE(maintenance_enabled, false) INTO v_global_maint FROM public.institution_settings WHERE id = 1;
  SELECT * INTO v_sch FROM public.schools WHERE id = p_school_id AND deleted_at IS NULL;
  IF v_sch IS NULL OR v_global_maint OR v_sch.status <> 'active' OR NOT v_sch.admissions_enabled OR v_sch.maintenance_enabled THEN
    RAISE EXCEPTION 'Admissions closed for selected school' USING ERRCODE = 'P0001';
  END IF;

  v_app_no := 'ADM-' || to_char(now(), 'YYYY') || '-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
  INSERT INTO public.admission_applications (
    school_id, program_id, application_no, applicant_name, email, phone, dob,
    guardian_name, guardian_phone, previous_institution, qualifying_exam_pct
  ) VALUES (
    p_school_id, p_program_id, v_app_no, trim(p_applicant_name), lower(trim(p_email)), trim(p_phone), p_dob,
    p_guardian_name, p_guardian_phone, p_previous_institution, p_qualifying_exam_pct
  ) RETURNING id INTO v_id;

  INSERT INTO public.domain_events (school_id, event_type, payload_json)
  VALUES (p_school_id, 'admission.submitted', jsonb_build_object('application_id', v_id, 'application_no', v_app_no, 'applicant_name', trim(p_applicant_name)));

  RETURN jsonb_build_object('ok', true, 'id', v_id, 'application_no', v_app_no, 'status', 'submitted');
END;
$$;

CREATE OR REPLACE FUNCTION public.check_admission_status_public(p_application_no text, p_email text)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_row record;
BEGIN
  SELECT a.application_no, a.applicant_name, a.status, a.remarks, a.created_at, s.name AS school_name, p.name AS program_name
  INTO v_row
  FROM public.admission_applications a
  JOIN public.schools s ON s.id = a.school_id
  LEFT JOIN public.programs p ON p.id = a.program_id
  WHERE upper(a.application_no) = upper(trim(p_application_no))
    AND lower(a.email) = lower(trim(p_email))
  LIMIT 1;

  IF v_row IS NULL THEN RETURN jsonb_build_object('found', false); END IF;
  RETURN jsonb_build_object(
    'found', true, 'application_no', v_row.application_no, 'applicant_name', v_row.applicant_name,
    'school_name', v_row.school_name, 'program_name', v_row.program_name, 'status', v_row.status,
    'remarks', v_row.remarks, 'submitted_at', v_row.created_at
  );
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_admission(p_application_id uuid, p_status text, p_remarks text DEFAULT NULL, p_section_id uuid DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_app record;
BEGIN
  SELECT * INTO v_app FROM public.admission_applications WHERE id = p_application_id;
  IF v_app IS NULL THEN RAISE EXCEPTION 'Application not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_app.school_id) OR NOT (private.is_school_admin(v_app.school_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.admission_applications
  SET status = p_status, remarks = COALESCE(p_remarks, remarks),
      allotted_section_id = COALESCE(p_section_id, allotted_section_id),
      reviewed_by = (SELECT auth.uid()), reviewed_at = now(), updated_at = now()
  WHERE id = p_application_id;

  RETURN jsonb_build_object('ok', true, 'status', p_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_assignment(p_assignment_id uuid, p_submission_text text DEFAULT NULL, p_attachment_path text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_assign record;
  v_stu_id uuid := (SELECT private.current_user_student_id());
  v_status text;
  v_sub_id uuid;
BEGIN
  IF v_stu_id IS NULL THEN RAISE EXCEPTION 'Student profile required' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v_assign FROM public.assignments WHERE id = p_assignment_id;
  IF v_assign IS NULL THEN RAISE EXCEPTION 'Assignment not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_assign.school_id) THEN RAISE EXCEPTION 'Blocked' USING ERRCODE = '42501'; END IF;

  v_status := CASE WHEN now() > v_assign.due_at THEN 'late' ELSE 'submitted' END;
  INSERT INTO public.assignment_submissions (school_id, assignment_id, student_id, submission_text, attachment_path, submitted_at, status)
  VALUES (v_assign.school_id, p_assignment_id, v_stu_id, p_submission_text, p_attachment_path, now(), v_status)
  ON CONFLICT (assignment_id, student_id) DO UPDATE
    SET submission_text = COALESCE(EXCLUDED.submission_text, assignment_submissions.submission_text),
        attachment_path = COALESCE(EXCLUDED.attachment_path, assignment_submissions.attachment_path),
        submitted_at = now(), status = v_status
  RETURNING id INTO v_sub_id;

  RETURN jsonb_build_object('ok', true, 'id', v_sub_id, 'status', v_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.grade_assignment_submission(p_submission_id uuid, p_marks numeric, p_feedback text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_sub record;
  v_role text := (SELECT private.current_user_role());
BEGIN
  SELECT s.*, a.max_marks, a.title INTO v_sub
  FROM public.assignment_submissions s JOIN public.assignments a ON a.id = s.assignment_id
  WHERE s.id = p_submission_id;
  IF v_sub IS NULL THEN RAISE EXCEPTION 'Submission not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_sub.school_id) OR v_role NOT IN ('faculty','school_admin','super_admin') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF p_marks < 0 OR p_marks > v_sub.max_marks THEN
    RAISE EXCEPTION 'Marks out of bounds (0..%)', v_sub.max_marks USING ERRCODE = 'P0001';
  END IF;

  UPDATE public.assignment_submissions
  SET marks_awarded = p_marks, feedback = p_feedback, graded_by = (SELECT auth.uid()), graded_at = now(), status = 'graded'
  WHERE id = p_submission_id;
  RETURN jsonb_build_object('ok', true, 'marks_awarded', p_marks);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_quiz_attempt(p_attempt_id uuid, p_answers jsonb)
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
  IF v_attempt.status <> 'in_progress' THEN RAISE EXCEPTION 'Attempt already submitted' USING ERRCODE = 'P0001'; END IF;

  SELECT * INTO v_quiz FROM public.quizzes WHERE id = v_attempt.quiz_id;
  SELECT COALESCE(SUM(marks), 0) INTO v_max_score FROM public.quiz_questions WHERE quiz_id = v_quiz.id;

  FOR v_ans IN SELECT * FROM jsonb_array_elements(p_answers)
  LOOP
    SELECT * INTO v_qq FROM public.quiz_questions WHERE id = (v_ans->>'quiz_question_id')::uuid AND quiz_id = v_quiz.id;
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

    INSERT INTO public.quiz_answers (school_id, attempt_id, quiz_question_id, selected_answer_json, is_correct, marks_awarded)
    VALUES (v_attempt.school_id, p_attempt_id, v_qq.id, v_selected, v_is_correct, v_awarded)
    ON CONFLICT (attempt_id, quiz_question_id) DO UPDATE
      SET selected_answer_json = EXCLUDED.selected_answer_json, is_correct = EXCLUDED.is_correct, marks_awarded = EXCLUDED.marks_awarded;
  END LOOP;

  UPDATE public.quiz_attempts
  SET submitted_at = now(), score = GREATEST(0, v_total_score), max_score = v_max_score, status = 'graded'
  WHERE id = p_attempt_id;

  RETURN jsonb_build_object('ok', true, 'score', GREATEST(0, v_total_score), 'max_score', v_max_score);
END;
$$;

CREATE OR REPLACE FUNCTION public.submit_feedback_response(p_survey_id uuid, p_answers_json jsonb)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_survey record;
  v_hash text;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Unauthorized' USING ERRCODE = '42501'; END IF;
  SELECT * INTO v_survey FROM public.feedback_surveys WHERE id = p_survey_id AND is_active = true;
  IF v_survey IS NULL THEN RAISE EXCEPTION 'Survey closed or not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_survey.school_id) OR v_survey.school_id <> private.current_user_school_id() THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_hash := encode(extensions.digest(v_survey.id::text || ':' || v_uid::text, 'sha256'), 'hex');
  INSERT INTO public.feedback_responses (school_id, survey_id, respondent_hash, answers_json)
  VALUES (v_survey.school_id, p_survey_id, v_hash, p_answers_json);
  RETURN jsonb_build_object('ok', true);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_hostel_gate_pass(p_pass_id uuid, p_status text, p_remark text DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_pass record;
  v_role text := (SELECT private.current_user_role());
  v_stu_prof uuid;
BEGIN
  SELECT * INTO v_pass FROM public.hostel_gate_passes WHERE id = p_pass_id;
  IF v_pass IS NULL THEN RAISE EXCEPTION 'Gate pass not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_pass.school_id) OR v_role NOT IN ('school_admin','faculty','super_admin') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.hostel_gate_passes
  SET status = p_status, warden_remark = COALESCE(p_remark, warden_remark), decided_by = (SELECT auth.uid()),
      actual_return_at = CASE WHEN p_status = 'returned' THEN now() ELSE actual_return_at END
  WHERE id = p_pass_id;

  SELECT profile_id INTO v_stu_prof FROM public.students WHERE id = v_pass.student_id;
  IF v_stu_prof IS NOT NULL THEN
    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
    VALUES (
      v_pass.school_id, v_stu_prof, 'hostel',
      'Hostel Gate Pass ' || upper(p_status),
      format('Your %s gate pass to %s is now %s.', v_pass.pass_type, v_pass.destination, upper(p_status)),
      jsonb_build_object('gate_pass_id', p_pass_id)
    );
  END IF;

  RETURN jsonb_build_object('ok', true, 'status', p_status);
END;
$$;

CREATE OR REPLACE FUNCTION public.update_bus_live_status(
  p_route_id uuid, p_trip_status text, p_current_stop_name text, p_eta_minutes integer DEFAULT NULL,
  p_lat double precision DEFAULT NULL, p_lng double precision DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_route record;
  v_role text := (SELECT private.current_user_role());
BEGIN
  SELECT * INTO v_route FROM public.transport_routes WHERE id = p_route_id;
  IF v_route IS NULL THEN RAISE EXCEPTION 'Route not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_route.school_id) OR v_role NOT IN ('school_admin','faculty','super_admin') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  UPDATE public.transport_routes
  SET trip_status = p_trip_status, current_stop_name = p_current_stop_name, eta_minutes = p_eta_minutes,
      current_lat = COALESCE(p_lat, current_lat), current_lng = COALESCE(p_lng, current_lng), last_ping_at = now()
  WHERE id = p_route_id;

  RETURN jsonb_build_object('ok', true, 'trip_status', p_trip_status, 'current_stop_name', p_current_stop_name);
END;
$$;

CREATE OR REPLACE FUNCTION public.issue_library_book(p_book_id uuid, p_borrower_profile_id uuid, p_days integer DEFAULT 14)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_book record;
  v_issue_school uuid;
  v_issue_id uuid;
BEGIN
  SELECT * INTO v_book FROM public.library_books WHERE id = p_book_id FOR UPDATE;
  IF v_book IS NULL THEN RAISE EXCEPTION 'Book not found' USING ERRCODE = 'P0002'; END IF;
  SELECT COALESCE(v_book.school_id, school_id) INTO v_issue_school FROM public.profiles WHERE id = p_borrower_profile_id;
  IF private.is_blocked_by_maintenance(v_issue_school) OR NOT (private.is_super_admin() OR private.is_school_admin(v_issue_school) OR private.current_user_role() = 'faculty') THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF v_book.available_copies <= 0 THEN RAISE EXCEPTION 'No copies currently available for issue' USING ERRCODE = 'P0001'; END IF;

  UPDATE public.library_books SET available_copies = available_copies - 1 WHERE id = p_book_id;
  INSERT INTO public.library_issues (school_id, book_id, borrower_profile_id, issued_by, due_at)
  VALUES (v_issue_school, p_book_id, p_borrower_profile_id, (SELECT auth.uid()), now() + make_interval(days => GREATEST(1, p_days)))
  RETURNING id INTO v_issue_id;

  RETURN jsonb_build_object('ok', true, 'issue_id', v_issue_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.return_library_book(p_issue_id uuid, p_fine_amount numeric DEFAULT 0)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_issue record;
BEGIN
  SELECT * INTO v_issue FROM public.library_issues WHERE id = p_issue_id FOR UPDATE;
  IF v_issue IS NULL THEN RAISE EXCEPTION 'Issue record not found' USING ERRCODE = 'P0002'; END IF;
  IF private.is_blocked_by_maintenance(v_issue.school_id) OR NOT (private.is_school_admin(v_issue.school_id) OR private.current_user_role() = 'faculty' OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;
  IF v_issue.status = 'returned' THEN RAISE EXCEPTION 'Book already returned' USING ERRCODE = 'P0001'; END IF;

  UPDATE public.library_issues SET status = 'returned', returned_at = now(), fine_amount = GREATEST(0, p_fine_amount) WHERE id = p_issue_id;
  UPDATE public.library_books SET available_copies = LEAST(total_copies, available_copies + 1) WHERE id = v_issue.book_id;

  RETURN jsonb_build_object('ok', true, 'fine_amount', GREATEST(0, p_fine_amount));
END;
$$;

CREATE OR REPLACE FUNCTION public.broadcast_platform_announcement(p_title text, p_body text, p_school_id uuid DEFAULT NULL)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_cnt int := 0;
  v_admin record;
BEGIN
  IF NOT private.is_super_admin() THEN RAISE EXCEPTION 'Super Admin required' USING ERRCODE = '42501'; END IF;

  FOR v_admin IN
    SELECT id, school_id FROM public.profiles
    WHERE role = 'school_admin' AND deleted_at IS NULL AND status = 'active'
      AND (p_school_id IS NULL OR school_id = p_school_id)
  LOOP
    INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
    VALUES (v_admin.school_id, v_admin.id, 'platform', trim(p_title), trim(p_body), jsonb_build_object('source', 'super_admin_broadcast'));
    v_cnt := v_cnt + 1;
  END LOOP;

  INSERT INTO public.domain_events (school_id, event_type, payload_json, status, processed_at)
  VALUES (p_school_id, 'institution.broadcast', jsonb_build_object('title', trim(p_title), 'sent_to', v_cnt), 'processed', now());

  RETURN jsonb_build_object('ok', true, 'recipients', v_cnt);
END;
$$;

CREATE OR REPLACE FUNCTION public.process_pending_domain_events(p_limit integer DEFAULT 50)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_ev record;
  v_processed int := 0;
  v_failed int := 0;
BEGIN
  IF current_user <> 'service_role' AND NOT private.is_super_admin() THEN
    RAISE EXCEPTION 'Unauthorized' USING ERRCODE = '42501';
  END IF;

  FOR v_ev IN
    SELECT * FROM public.domain_events
    WHERE status IN ('pending', 'retry') AND (next_retry_at IS NULL OR next_retry_at <= now())
    ORDER BY created_at LIMIT p_limit FOR UPDATE SKIP LOCKED
  LOOP
    BEGIN
      IF v_ev.event_type = 'attendance.correction_requested' AND v_ev.school_id IS NOT NULL THEN
        INSERT INTO public.notifications (school_id, user_id, category, title, body, data_json)
        SELECT v_ev.school_id, p.id, 'attendance', 'Attendance correction awaiting review', 'A faculty member requested an attendance edit.', v_ev.payload_json
        FROM public.profiles p WHERE p.school_id = v_ev.school_id AND p.role = 'school_admin' AND p.deleted_at IS NULL;
      END IF;

      UPDATE public.domain_events SET status = 'processed', processed_at = now(), last_error = NULL WHERE id = v_ev.id;
      v_processed := v_processed + 1;
    EXCEPTION WHEN OTHERS THEN
      UPDATE public.domain_events
      SET attempts = attempts + 1, status = CASE WHEN attempts + 1 >= 3 THEN 'dead_letter' ELSE 'retry' END,
          next_retry_at = now() + interval '5 minutes', last_error = SQLERRM
      WHERE id = v_ev.id;
      v_failed := v_failed + 1;
    END;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'processed', v_processed, 'failed', v_failed);
END;
$$;

CREATE OR REPLACE FUNCTION public.retry_domain_event(p_event_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NOT private.is_super_admin() THEN RAISE EXCEPTION 'Super Admin required' USING ERRCODE = '42501'; END IF;
  UPDATE public.domain_events SET status = 'pending', attempts = 0, next_retry_at = now(), last_error = NULL WHERE id = p_event_id;
  RETURN public.process_pending_domain_events(10);
END;
$$;

CREATE OR REPLACE FUNCTION public.run_nightly_maintenance()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  DELETE FROM public.auth_attempts WHERE last_attempt_at < now() - interval '24 hours';

  INSERT INTO public.attendance_summary (school_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
  SELECT
    ases.school_id, ar.student_id, ases.subject_id,
    COUNT(*)::int,
    COUNT(*) FILTER (WHERE ar.status = 'present')::int,
    COUNT(*) FILTER (WHERE ar.status = 'late')::int,
    COUNT(*) FILTER (WHERE ar.status = 'excused')::int,
    ROUND(CASE WHEN COUNT(*) = 0 THEN 0 ELSE (COUNT(*) FILTER (WHERE ar.status IN ('present','late','excused'))::numeric * 100.0 / COUNT(*)) END, 2)
  FROM public.attendance_records ar
  JOIN public.attendance_sessions ases ON ases.id = ar.session_id
  GROUP BY ases.school_id, ar.student_id, ases.subject_id
  ON CONFLICT (student_id, subject_id) DO UPDATE
    SET total_sessions = EXCLUDED.total_sessions, present_count = EXCLUDED.present_count,
        late_count = EXCLUDED.late_count, excused_count = EXCLUDED.excused_count,
        percentage = EXCLUDED.percentage, updated_at = now();
END;
$$;

-- Re-grant RPC execution strictly to authenticated (+ anon ONLY on public admission/certificate verify)
REVOKE ALL ON FUNCTION public.decide_cross_school_request(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.save_attendance_batch(uuid, uuid, uuid, uuid, date, text, text, jsonb) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.set_maintenance(text, uuid, boolean, text, timestamptz) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.broadcast_platform_announcement(text, text, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.decide_admission(uuid, text, text, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.run_nightly_maintenance() FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.list_public_admission_programs(text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.submit_public_admission(uuid, uuid, text, text, text, date, text, text, text, numeric) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.check_admission_status_public(text, text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.verify_certificate_public(text) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_role_dashboard_summary() TO authenticated;
GRANT EXECUTE ON FUNCTION public.decide_cross_school_request(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.set_maintenance(text, uuid, boolean, text, timestamptz) TO authenticated;
GRANT EXECUTE ON FUNCTION public.broadcast_platform_announcement(text, text, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.save_attendance_batch(uuid, uuid, uuid, uuid, date, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.transfer_student(uuid, uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.promote_class(uuid, uuid, boolean, uuid[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.publish_exam(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.validate_marks(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_marks(uuid) TO authenticated;
