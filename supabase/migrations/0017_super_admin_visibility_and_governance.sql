-- Migration 0017: Super Admin Visibility Controls (Show/Hide) & College-wide Broadcast Governance

-- 1. Allow college-wide announcements (school_id IS NULL) and 'school_admins' / 'class' target scopes
ALTER TABLE public.announcements
  ALTER COLUMN school_id DROP NOT NULL;

ALTER TABLE public.announcements
  DROP CONSTRAINT IF EXISTS announcements_target_scope_check;

ALTER TABLE public.announcements
  ADD CONSTRAINT announcements_target_scope_check
  CHECK (target_scope = ANY (ARRAY['all'::text, 'school_admins'::text, 'faculty'::text, 'students'::text, 'department'::text, 'section'::text, 'class'::text]));

-- 2. College-wide module & feature visibility controls
ALTER TABLE public.institution_settings
  ADD COLUMN IF NOT EXISTS visibility_controls_json jsonb NOT NULL DEFAULT '{
    "modules": {
      "academics": true,
      "attendance": true,
      "exams": true,
      "omr": true,
      "quizzes": true,
      "assignments": true,
      "fees": true,
      "hostel": true,
      "transport": true,
      "library": true,
      "placements": true,
      "clubs_events": true,
      "certificates": true,
      "admissions": true,
      "ai_prep": true,
      "campus_services": true,
      "notices": true
    },
    "role_hidden": {
      "student": [],
      "faculty": [],
      "school_admin": []
    },
    "feature_switches": {
      "allow_student_leave_apply": true,
      "allow_student_ai_chat": true,
      "allow_student_self_registration": true,
      "allow_student_revaluation": true,
      "allow_student_document_requests": true,
      "allow_student_hostel_gatepass": true,
      "allow_faculty_omr_scan": true,
      "allow_faculty_quiz_publish": true,
      "allow_faculty_assignments": true,
      "allow_faculty_notice_post": true,
      "allow_school_admin_admissions": true,
      "allow_school_admin_fee_edits": true,
      "show_leaderboard_to_students": false,
      "show_fee_dues_banner": true,
      "show_attendance_shortage_alerts": true
    }
  }'::jsonb;

-- Backfill existing singleton row if needed
UPDATE public.institution_settings
SET visibility_controls_json = '{
  "modules": {
    "academics": true,
    "attendance": true,
    "exams": true,
    "omr": true,
    "quizzes": true,
    "assignments": true,
    "fees": true,
    "hostel": true,
    "transport": true,
    "library": true,
    "placements": true,
    "clubs_events": true,
    "certificates": true,
    "admissions": true,
    "ai_prep": true,
    "campus_services": true,
    "notices": true
  },
  "role_hidden": {
    "student": [],
    "faculty": [],
    "school_admin": []
  },
  "feature_switches": {
    "allow_student_leave_apply": true,
    "allow_student_ai_chat": true,
    "allow_student_self_registration": true,
    "allow_student_revaluation": true,
    "allow_student_document_requests": true,
    "allow_student_hostel_gatepass": true,
    "allow_faculty_omr_scan": true,
    "allow_faculty_quiz_publish": true,
    "allow_faculty_assignments": true,
    "allow_faculty_notice_post": true,
    "allow_school_admin_admissions": true,
    "allow_school_admin_fee_edits": true,
    "show_leaderboard_to_students": false,
    "show_fee_dues_banner": true,
    "show_attendance_shortage_alerts": true
  }
}'::jsonb
WHERE id = 1 AND (visibility_controls_json IS NULL OR visibility_controls_json = '{}'::jsonb);

-- 3. Per-school visibility override JSON (managed only by Super Admin)
ALTER TABLE public.schools
  ADD COLUMN IF NOT EXISTS visibility_controls_json jsonb NOT NULL DEFAULT '{}'::jsonb;

CREATE OR REPLACE FUNCTION private.prevent_school_flag_mutation()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
BEGIN
  IF current_user IN ('service_role', 'postgres', 'supabase_admin')
     OR private.is_super_admin() THEN
    RETURN NEW;
  END IF;

  IF NEW.code IS DISTINCT FROM OLD.code
     OR NEW.status IS DISTINCT FROM OLD.status
     OR NEW.omr_enabled IS DISTINCT FROM OLD.omr_enabled
     OR NEW.ai_enabled IS DISTINCT FROM OLD.ai_enabled
     OR NEW.quizzes_enabled IS DISTINCT FROM OLD.quizzes_enabled
     OR NEW.fees_enabled IS DISTINCT FROM OLD.fees_enabled
     OR NEW.certificates_enabled IS DISTINCT FROM OLD.certificates_enabled
     OR NEW.admissions_enabled IS DISTINCT FROM OLD.admissions_enabled
     OR NEW.hostel_enabled IS DISTINCT FROM OLD.hostel_enabled
     OR NEW.transport_enabled IS DISTINCT FROM OLD.transport_enabled
     OR NEW.library_enabled IS DISTINCT FROM OLD.library_enabled
     OR NEW.placements_enabled IS DISTINCT FROM OLD.placements_enabled
     OR NEW.allow_policy_overrides IS DISTINCT FROM OLD.allow_policy_overrides
     OR NEW.max_students IS DISTINCT FROM OLD.max_students
     OR NEW.max_faculty IS DISTINCT FROM OLD.max_faculty
     OR NEW.storage_quota_mb IS DISTINCT FROM OLD.storage_quota_mb
     OR NEW.maintenance_enabled IS DISTINCT FROM OLD.maintenance_enabled
     OR NEW.maintenance_message IS DISTINCT FROM OLD.maintenance_message
     OR NEW.maintenance_ends_at IS DISTINCT FROM OLD.maintenance_ends_at
     OR NEW.visibility_controls_json IS DISTINCT FROM OLD.visibility_controls_json
     OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
    RAISE EXCEPTION 'Only Super Admin can change school flags, visibility, limits, suspension, or maintenance'
      USING ERRCODE = '42501';
  END IF;

  RETURN NEW;
END;
$function$;

-- 4. Enrich Super Admin dashboard RPC summary with college-wide broadcasts & academic counts
CREATE OR REPLACE FUNCTION public.get_role_dashboard_summary()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
      'total_departments', (SELECT COUNT(*)::int FROM public.departments),
      'total_exams', (SELECT COUNT(*)::int FROM public.exams),
      'college_broadcasts', (SELECT COUNT(*)::int FROM public.announcements WHERE school_id IS NULL),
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
$function$;
