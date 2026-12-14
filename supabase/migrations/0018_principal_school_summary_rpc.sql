-- School-scoped summary RPC for Principal / Super Admin school workspace & School Admin

CREATE OR REPLACE FUNCTION public.get_school_dashboard_summary(p_school_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SECURITY INVOKER
 SET search_path TO ''
AS $function$
DECLARE
  v_uid uuid := (SELECT auth.uid());
  v_unread int := 0;
BEGIN
  IF v_uid IS NULL OR NOT (
    private.is_super_admin() OR private.is_school_admin(p_school_id)
  ) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT COUNT(*)::int INTO v_unread
  FROM public.notifications
  WHERE user_id = v_uid AND is_read = false;

  RETURN jsonb_build_object(
    'unread_notifications', v_unread,
    'total_students', (SELECT COUNT(*)::int FROM public.students WHERE school_id = p_school_id AND is_active = true),
    'total_faculty', (SELECT COUNT(*)::int FROM public.faculty WHERE school_id = p_school_id AND is_active = true),
    'total_departments', (SELECT COUNT(*)::int FROM public.departments WHERE school_id = p_school_id),
    'total_classes', (SELECT COUNT(*)::int FROM public.classes WHERE school_id = p_school_id),
    'total_sections', (SELECT COUNT(*)::int FROM public.sections WHERE school_id = p_school_id),
    'published_exams', (SELECT COUNT(*)::int FROM public.exams WHERE school_id = p_school_id AND is_published = true),
    'pending_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE school_id = p_school_id AND status = 'pending'),
    'pending_marks_validation', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE school_id = p_school_id AND status = 'submitted'),
    'pending_corrections', (SELECT COUNT(*)::int FROM public.attendance_corrections WHERE school_id = p_school_id AND status = 'pending'),
    'pending_revaluations', (SELECT COUNT(*)::int FROM public.revaluation_requests WHERE school_id = p_school_id AND status = 'pending'),
    'pending_cross_school_requests', (SELECT COUNT(*)::int FROM public.cross_school_requests WHERE (source_school_id = p_school_id OR target_school_id = p_school_id) AND status IN ('pending','source_approved','target_approved')),
    'total_fee_dues', (SELECT COALESCE(SUM(GREATEST(0, assigned_amount - discount_amount - paid_amount)), 0) FROM public.fee_allocations WHERE school_id = p_school_id AND status IN ('unpaid','partial')),
    'students_without_enrollment', (SELECT COUNT(*)::int FROM public.students st WHERE st.school_id = p_school_id AND st.is_active = true AND NOT EXISTS (SELECT 1 FROM public.class_enrollments ce WHERE ce.student_id = st.id AND ce.status = 'active')),
    'setup_step', (SELECT setup_step FROM public.schools WHERE id = p_school_id)
  );
END;
$function$;

GRANT EXECUTE ON FUNCTION public.get_school_dashboard_summary(uuid) TO authenticated;
