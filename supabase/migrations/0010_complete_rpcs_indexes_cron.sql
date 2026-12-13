-- Catalyst Migration 0010: Complete RPCs, Outbox Worker, Performance Indexes & Scheduled Maintenance

-- =============================================================================
-- 1. PERFORMANCE: COVERING INDEXES FOR ALL UNINDEXED FOREIGN KEYS
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_acad_cal_events_created_by ON public.academic_calendar_events(created_by);
CREATE INDEX IF NOT EXISTS idx_acad_cal_events_term ON public.academic_calendar_events(term_id);
CREATE INDEX IF NOT EXISTS idx_att_corr_requested_by ON public.attendance_corrections(requested_by);
CREATE INDEX IF NOT EXISTS idx_att_corr_reviewed_by ON public.attendance_corrections(reviewed_by);
CREATE INDEX IF NOT EXISTS idx_device_tokens_college ON public.device_tokens(college_id);
CREATE INDEX IF NOT EXISTS idx_domain_events_college ON public.domain_events(college_id);
CREATE INDEX IF NOT EXISTS idx_exam_marks_validated_by ON public.exam_marks(validated_by);
CREATE INDEX IF NOT EXISTS idx_exams_created_by ON public.exams(created_by);
CREATE INDEX IF NOT EXISTS idx_hall_tickets_exam ON public.hall_tickets(exam_id);
CREATE INDEX IF NOT EXISTS idx_impersonation_college ON public.impersonation_sessions(college_id);
CREATE INDEX IF NOT EXISTS idx_model_papers_class ON public.model_papers(class_id);
CREATE INDEX IF NOT EXISTS idx_model_papers_subject ON public.model_papers(subject_id);
CREATE INDEX IF NOT EXISTS idx_model_papers_uploaded_by ON public.model_papers(uploaded_by);
CREATE INDEX IF NOT EXISTS idx_notifications_college ON public.notifications(college_id);
CREATE INDEX IF NOT EXISTS idx_omr_exams_created_by ON public.omr_exams(created_by);
CREATE INDEX IF NOT EXISTS idx_omr_exams_qpaper ON public.omr_exams(question_paper_id);
CREATE INDEX IF NOT EXISTS idx_omr_exams_template ON public.omr_exams(template_id);
CREATE INDEX IF NOT EXISTS idx_omr_results_student ON public.omr_results(student_id);
CREATE INDEX IF NOT EXISTS idx_omr_batches_omr_exam ON public.omr_scan_batches(omr_exam_id);
CREATE INDEX IF NOT EXISTS idx_omr_batches_started_by ON public.omr_scan_batches(started_by);
CREATE INDEX IF NOT EXISTS idx_prog_subj_program ON public.program_subjects(program_id);
CREATE INDEX IF NOT EXISTS idx_qbanks_created_by ON public.question_banks(created_by);
CREATE INDEX IF NOT EXISTS idx_qbanks_subject ON public.question_banks(subject_id);
CREATE INDEX IF NOT EXISTS idx_qpapers_class ON public.question_papers(class_id);
CREATE INDEX IF NOT EXISTS idx_qpapers_created_by ON public.question_papers(created_by);
CREATE INDEX IF NOT EXISTS idx_qpapers_exam_subj ON public.question_papers(exam_subject_id);
CREATE INDEX IF NOT EXISTS idx_qpapers_subject ON public.question_papers(subject_id);
CREATE INDEX IF NOT EXISTS idx_questions_created_by ON public.questions(created_by);
CREATE INDEX IF NOT EXISTS idx_questions_unit ON public.questions(unit_id);
CREATE INDEX IF NOT EXISTS idx_quiz_answers_college ON public.quiz_answers(college_id);
CREATE INDEX IF NOT EXISTS idx_quiz_answers_qq ON public.quiz_answers(quiz_question_id);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_student ON public.quiz_attempts(student_id);
CREATE INDEX IF NOT EXISTS idx_quiz_questions_college ON public.quiz_questions(college_id);
CREATE INDEX IF NOT EXISTS idx_quiz_questions_q ON public.quiz_questions(question_id);
CREATE INDEX IF NOT EXISTS idx_quizzes_class ON public.quizzes(class_id);
CREATE INDEX IF NOT EXISTS idx_quizzes_created_by ON public.quizzes(created_by);
CREATE INDEX IF NOT EXISTS idx_quizzes_section ON public.quizzes(section_id);
CREATE INDEX IF NOT EXISTS idx_quizzes_subject ON public.quizzes(subject_id);
CREATE INDEX IF NOT EXISTS idx_result_subjects_es ON public.result_subjects(exam_subject_id);
CREATE INDEX IF NOT EXISTS idx_result_subjects_subj ON public.result_subjects(subject_id);
CREATE INDEX IF NOT EXISTS idx_results_student ON public.results(student_id);
CREATE INDEX IF NOT EXISTS idx_reval_decided_by ON public.revaluation_requests(decided_by);
CREATE INDEX IF NOT EXISTS idx_reval_exam_subj ON public.revaluation_requests(exam_subject_id);
CREATE INDEX IF NOT EXISTS idx_tt_subs_created_by ON public.timetable_substitutions(created_by);
CREATE INDEX IF NOT EXISTS idx_tt_subs_orig_fac ON public.timetable_substitutions(original_faculty_id);

-- =============================================================================
-- 2. ENABLE EXTENSIONS (pg_trgm, pg_cron) SAFELY
-- =============================================================================
DO $$
BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_trgm;
EXCEPTION WHEN OTHERS THEN
  NULL;
END $$;

DO $$
BEGIN
  CREATE EXTENSION IF NOT EXISTS pg_cron;
EXCEPTION WHEN OTHERS THEN
  NULL;
END $$;

-- =============================================================================
-- 3. STORAGE POLICIES FOR COLLEGE LOGOS & STUDENT DOCUMENTS BUCKETS
-- =============================================================================
DROP POLICY IF EXISTS "college_logos_staff_write" ON storage.objects;
CREATE POLICY "college_logos_staff_write" ON storage.objects
  FOR ALL TO authenticated
  USING (
    bucket_id = 'college-logos'
    AND (private.is_super_admin() OR (private.is_college_admin(private.current_user_college_id()) AND (storage.foldername(name))[1] = private.current_user_college_id()::text))
  )
  WITH CHECK (
    bucket_id = 'college-logos'
    AND (private.is_super_admin() OR (private.is_college_admin(private.current_user_college_id()) AND (storage.foldername(name))[1] = private.current_user_college_id()::text))
  );

DROP POLICY IF EXISTS "college_logos_public_read" ON storage.objects;
CREATE POLICY "college_logos_public_read" ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id = 'college-logos');

-- =============================================================================
-- 4. UPGRADED SAVE_ATTENDANCE_BATCH WITH EDIT-WINDOW ENFORCEMENT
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
  IF private.is_blocked_by_maintenance(p_college_id) THEN
    RAISE EXCEPTION 'Blocked by maintenance or suspension' USING ERRCODE = '42501';
  END IF;

  IF NOT (private.is_college_admin(p_college_id) OR (v_role = 'faculty' AND private.current_user_college_id() = p_college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  IF p_idempotency_key IS NOT NULL AND p_idempotency_key <> '' THEN
    SELECT id, created_at INTO v_session_id, v_existing_created
    FROM public.attendance_sessions
    WHERE college_id = p_college_id AND idempotency_key = p_idempotency_key
    LIMIT 1;
  END IF;

  IF v_session_id IS NULL THEN
    SELECT id, created_at INTO v_session_id, v_existing_created
    FROM public.attendance_sessions
    WHERE college_id = p_college_id
      AND section_id = p_section_id
      AND subject_id = p_subject_id
      AND session_date = p_session_date
    ORDER BY created_at DESC
    LIMIT 1;
  END IF;

  SELECT attendance_threshold_pct, attendance_edit_window_hours
  INTO v_threshold, v_edit_hours
  FROM public.colleges WHERE id = p_college_id;

  IF v_session_id IS NOT NULL THEN
    IF private.is_college_admin(p_college_id) OR private.is_super_admin() THEN
      v_can_override := true;
    ELSE
      SELECT EXISTS(
        SELECT 1 FROM public.faculty f
        JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
        WHERE f.profile_id = v_uid AND fp.can_manage_attendance_exceptions = true
      ) INTO v_can_override;
    END IF;

    IF NOT v_can_override AND v_existing_created + make_interval(hours => COALESCE(v_edit_hours, 24)) < now() THEN
      RAISE EXCEPTION 'Attendance edit window (%h) expired. Submit a correction request to College Admin.', COALESCE(v_edit_hours, 24)
        USING ERRCODE = 'P0001';
    END IF;

    UPDATE public.attendance_sessions
    SET topic_covered = COALESCE(NULLIF(trim(p_topic_covered), ''), topic_covered),
        updated_at = now()
    WHERE id = v_session_id;
  ELSE
    INSERT INTO public.attendance_sessions (
      college_id, section_id, subject_id, faculty_id, session_date, topic_covered, idempotency_key, is_finalized, client_created_at
    ) VALUES (
      p_college_id, p_section_id, p_subject_id, p_faculty_id, p_session_date, NULLIF(trim(p_topic_covered), ''), NULLIF(trim(p_idempotency_key), ''), true, now()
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

    IF v_stu_profile IS NOT NULL AND v_pct < COALESCE(v_threshold, 75.0) THEN
      INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
      VALUES (
        p_college_id,
        v_stu_profile,
        'attendance',
        format('Attendance shortage alert: %s', COALESCE(v_subj_name, 'Subject')),
        format('Your attendance dropped to %s%% (required: %s%%).', v_pct, COALESCE(v_threshold, 75.0)),
        jsonb_build_object('subject_id', p_subject_id, 'percentage', v_pct)
      );
      INSERT INTO public.domain_events (college_id, event_type, payload_json, status, processed_at)
      VALUES (p_college_id, 'attendance.shortage', jsonb_build_object('student_id', v_stu_id, 'subject_id', p_subject_id, 'percentage', v_pct), 'processed', now());
    END IF;

    v_saved_count := v_saved_count + 1;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'session_id', v_session_id, 'saved_count', v_saved_count);
END;
$$;

-- =============================================================================
-- 5. ATTENDANCE CORRECTION REQUEST & DECISION RPCs
-- =============================================================================
CREATE OR REPLACE FUNCTION public.request_attendance_correction(
  p_record_id uuid,
  p_new_status text,
  p_reason text
)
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
  IF v_rec IS NULL THEN
    RAISE EXCEPTION 'Attendance record not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_rec.college_id) OR NOT (private.is_college_admin(v_rec.college_id) OR (private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_rec.college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.attendance_corrections (
    college_id, record_id, requested_by, old_status, new_status, reason, status
  ) VALUES (
    v_rec.college_id, p_record_id, v_uid, v_rec.status, p_new_status, trim(p_reason), 'pending'
  ) RETURNING id INTO v_corr_id;

  INSERT INTO public.domain_events (college_id, event_type, payload_json)
  VALUES (v_rec.college_id, 'attendance.correction_requested', jsonb_build_object('correction_id', v_corr_id, 'record_id', p_record_id));

  RETURN jsonb_build_object('ok', true, 'correction_id', v_corr_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_attendance_correction(
  p_correction_id uuid,
  p_decision text,
  p_comment text DEFAULT NULL
)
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
  IF v_corr IS NULL THEN
    RAISE EXCEPTION 'Correction request not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_corr.college_id) THEN
    RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501';
  END IF;

  IF private.is_college_admin(v_corr.college_id) OR private.is_super_admin() THEN
    v_can := true;
  ELSIF private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_corr.college_id THEN
    SELECT EXISTS(
      SELECT 1 FROM public.faculty f
      JOIN public.faculty_permissions fp ON fp.faculty_id = f.id
      WHERE f.profile_id = v_uid AND fp.can_manage_attendance_exceptions = true
    ) INTO v_can;
  END IF;

  IF NOT v_can THEN
    RAISE EXCEPTION 'Not authorized to decide attendance corrections' USING ERRCODE = '42501';
  END IF;

  UPDATE public.attendance_corrections
  SET status = p_decision,
      reviewed_by = v_uid,
      review_comment = p_comment,
      reviewed_at = now()
  WHERE id = p_correction_id;

  IF p_decision = 'approved' THEN
    UPDATE public.attendance_records
    SET status = v_corr.new_status,
        updated_at = now()
    WHERE id = v_corr.record_id
    RETURNING * INTO v_rec;

    SELECT * INTO v_sess FROM public.attendance_sessions WHERE id = v_rec.session_id;

    INSERT INTO public.attendance_summary (college_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
    SELECT
      v_rec.college_id,
      v_rec.student_id,
      v_sess.subject_id,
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
    WHERE ar.student_id = v_rec.student_id AND ases.subject_id = v_sess.subject_id
    ON CONFLICT (student_id, subject_id) DO UPDATE
      SET total_sessions = EXCLUDED.total_sessions,
          present_count = EXCLUDED.present_count,
          late_count = EXCLUDED.late_count,
          excused_count = EXCLUDED.excused_count,
          percentage = EXCLUDED.percentage,
          updated_at = now();
  END IF;

  INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
  VALUES (
    v_corr.college_id, v_corr.requested_by, 'attendance',
    format('Attendance correction %s', p_decision),
    COALESCE(p_comment, format('Status updated to %s.', v_corr.new_status)),
    jsonb_build_object('correction_id', p_correction_id, 'decision', p_decision)
  );

  RETURN jsonb_build_object('ok', true, 'decision', p_decision);
END;
$$;

-- =============================================================================
-- 6. REVALUATION WORKFLOW RPCs & PER-SUBJECT GRADE FIX IN PUBLISH_EXAM
-- =============================================================================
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
  v_cgpa numeric(4,2);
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

    SELECT ROUND(AVG(r_prev.sgpa), 2) INTO v_cgpa
    FROM public.results r_prev
    WHERE r_prev.student_id = v_stu.student_id AND r_prev.exam_id <> p_exam_id;
    v_cgpa := COALESCE(ROUND((COALESCE(v_cgpa, v_gpa) + v_gpa) / CASE WHEN v_cgpa IS NULL THEN 1.0 ELSE 2.0 END, 2), v_gpa);

    INSERT INTO public.results (
      college_id, exam_id, term_id, student_id, version, total_marks, max_total, percentage, grade, sgpa, cgpa, verdict, published_at
    ) VALUES (
      v_exam.college_id, p_exam_id, v_exam.term_id, v_stu.student_id, 1,
      v_stu.total_obt, v_stu.total_max, v_pct, v_grade, v_gpa, v_cgpa, v_verdict, now()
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

CREATE OR REPLACE FUNCTION public.submit_revaluation_request(
  p_exam_subject_id uuid,
  p_reason text
)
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
  IF v_stu_id IS NULL THEN
    RAISE EXCEPTION 'Student profile required' USING ERRCODE = '42501';
  END IF;

  SELECT em.* INTO v_mark
  FROM public.exam_marks em
  WHERE em.exam_subject_id = p_exam_subject_id AND em.student_id = v_stu_id;

  IF v_mark IS NULL OR v_mark.status <> 'published' THEN
    RAISE EXCEPTION 'Published marks required for revaluation' USING ERRCODE = 'P0001';
  END IF;
  IF private.is_blocked_by_maintenance(v_mark.college_id) THEN
    RAISE EXCEPTION 'Maintenance active' USING ERRCODE = '42501';
  END IF;

  INSERT INTO public.revaluation_requests (
    college_id, exam_subject_id, student_id, reason, status, old_marks
  ) VALUES (
    v_mark.college_id, p_exam_subject_id, v_stu_id, trim(p_reason), 'pending', v_mark.marks_obtained
  ) RETURNING id INTO v_req_id;

  RETURN jsonb_build_object('ok', true, 'request_id', v_req_id);
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_revaluation(
  p_request_id uuid,
  p_decision text,
  p_new_marks numeric DEFAULT NULL,
  p_comment text DEFAULT NULL
)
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
  IF v_req IS NULL THEN
    RAISE EXCEPTION 'Revaluation request not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_req.college_id) OR NOT (private.is_college_admin(v_req.college_id) OR private.is_super_admin()) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  SELECT * INTO v_es FROM public.exam_subjects WHERE id = v_req.exam_subject_id;
  SELECT profile_id INTO v_stu_profile FROM public.students WHERE id = v_req.student_id;

  UPDATE public.revaluation_requests
  SET status = p_decision,
      new_marks = COALESCE(p_new_marks, old_marks),
      decided_by = v_uid,
      decision_comment = p_comment,
      decided_at = now()
  WHERE id = p_request_id;

  IF p_decision = 'approved' AND p_new_marks IS NOT NULL THEN
    UPDATE public.exam_marks
    SET marks_obtained = p_new_marks,
        edit_reason = COALESCE(NULLIF(trim(p_comment), ''), 'Revaluation adjustment'),
        updated_at = now()
    WHERE exam_subject_id = v_req.exam_subject_id AND student_id = v_req.student_id;

    PERFORM public.publish_exam(v_es.exam_id);
  END IF;

  IF v_stu_profile IS NOT NULL THEN
    INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
    VALUES (
      v_req.college_id, v_stu_profile, 'results',
      format('Revaluation %s', p_decision),
      COALESCE(p_comment, format('Updated marks: %s', COALESCE(p_new_marks, v_req.old_marks))),
      jsonb_build_object('request_id', p_request_id, 'decision', p_decision)
    );
  END IF;

  RETURN jsonb_build_object('ok', true, 'decision', p_decision);
END;
$$;

-- =============================================================================
-- 7. OMR DISCARD & RECOMPUTE SCORES + PLATFORM BROADCAST + OUTBOX WORKER
-- =============================================================================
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
  IF v_scan IS NULL THEN
    RAISE EXCEPTION 'Scan not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_scan.college_id) OR NOT (private.is_college_admin(v_scan.college_id) OR (private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_scan.college_id)) THEN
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
  v_keys jsonb;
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
  IF v_exam IS NULL THEN
    RAISE EXCEPTION 'OMR exam not found' USING ERRCODE = 'P0002';
  END IF;
  IF private.is_blocked_by_maintenance(v_exam.college_id) OR NOT (private.is_college_admin(v_exam.college_id) OR (private.current_user_role() = 'faculty' AND private.current_user_college_id() = v_exam.college_id)) THEN
    RAISE EXCEPTION 'Forbidden' USING ERRCODE = '42501';
  END IF;

  v_pos := COALESCE((v_exam.marking_scheme_json->>'correct')::numeric, 1.0);
  v_neg := COALESCE((v_exam.marking_scheme_json->>'wrong')::numeric, 0.0);
  v_unm := COALESCE((v_exam.marking_scheme_json->>'unmarked')::numeric, 0.0);
  v_mul := COALESCE((v_exam.marking_scheme_json->>'multi')::numeric, v_neg);

  FOR v_scan IN SELECT * FROM public.omr_scans WHERE omr_exam_id = p_omr_exam_id
  LOOP
    v_set_key := COALESCE(
      v_exam.answer_keys_json -> COALESCE(v_scan.detected_set, 'A'),
      v_exam.answer_keys_json -> 'A',
      '{}'::jsonb
    );
    v_score := 0;
    v_corr_cnt := 0;
    v_err_cnt := 0;
    v_blank_cnt := 0;
    v_mul_cnt := 0;

    FOR v_qkey, v_resp IN SELECT key, value FROM jsonb_each(COALESCE(v_scan.responses_json, '{}'::jsonb))
    LOOP
      v_correct_ans := upper(COALESCE(v_set_key ->> v_qkey, ''));
      v_marked := COALESCE(v_resp -> 'marked', '[]'::jsonb);

      IF jsonb_array_length(v_marked) = 0 THEN
        v_score := v_score + v_unm;
        v_blank_cnt := v_blank_cnt + 1;
      ELSIF jsonb_array_length(v_marked) > 1 THEN
        v_score := v_score + v_mul;
        v_mul_cnt := v_mul_cnt + 1;
      ELSIF v_correct_ans <> '' AND upper(v_marked ->> 0) = v_correct_ans THEN
        v_score := v_score + v_pos;
        v_corr_cnt := v_corr_cnt + 1;
      ELSIF v_correct_ans <> '' THEN
        v_score := v_score + v_neg;
        v_err_cnt := v_err_cnt + 1;
      END IF;
    END LOOP;

    v_score := ROUND(v_score, 2);

    UPDATE public.omr_scans SET score = v_score, updated_at = now() WHERE id = v_scan.id;
    UPDATE public.omr_results
    SET total_score = v_score,
        correct_count = v_corr_cnt,
        incorrect_count = v_err_cnt,
        unmarked_count = v_blank_cnt,
        multi_count = v_mul_cnt
    WHERE scan_id = v_scan.id;

    v_updated := v_updated + 1;
  END LOOP;

  RETURN jsonb_build_object('ok', true, 'recomputed_count', v_updated);
END;
$$;

CREATE OR REPLACE FUNCTION public.broadcast_platform_announcement(
  p_title text,
  p_body text,
  p_college_id uuid DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_cnt int := 0;
  v_admin record;
BEGIN
  IF NOT private.is_super_admin() THEN
    RAISE EXCEPTION 'Super Admin required' USING ERRCODE = '42501';
  END IF;

  FOR v_admin IN
    SELECT id, college_id
    FROM public.profiles
    WHERE role = 'college_admin'
      AND deleted_at IS NULL
      AND status = 'active'
      AND (p_college_id IS NULL OR college_id = p_college_id)
  LOOP
    INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
    VALUES (v_admin.college_id, v_admin.id, 'platform', trim(p_title), trim(p_body), jsonb_build_object('source', 'super_admin_broadcast'));
    v_cnt := v_cnt + 1;
  END LOOP;

  INSERT INTO public.domain_events (college_id, event_type, payload_json, status, processed_at)
  VALUES (p_college_id, 'platform.broadcast', jsonb_build_object('title', trim(p_title), 'sent_to', v_cnt), 'processed', now());

  RETURN jsonb_build_object('ok', true, 'recipients', v_cnt);
END;
$$;

CREATE OR REPLACE FUNCTION public.process_pending_domain_events(p_limit int DEFAULT 50)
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
    WHERE status IN ('pending', 'retry')
      AND (next_retry_at IS NULL OR next_retry_at <= now())
    ORDER BY created_at
    LIMIT p_limit
    FOR UPDATE SKIP LOCKED
  LOOP
    BEGIN
      IF v_ev.event_type = 'attendance.correction_requested' AND v_ev.college_id IS NOT NULL THEN
        INSERT INTO public.notifications (college_id, user_id, category, title, body, data_json)
        SELECT v_ev.college_id, p.id, 'attendance', 'Attendance correction awaiting review', 'A faculty member requested an attendance edit.', v_ev.payload_json
        FROM public.profiles p WHERE p.college_id = v_ev.college_id AND p.role = 'college_admin' AND p.deleted_at IS NULL;
      END IF;

      UPDATE public.domain_events
      SET status = 'processed',
          processed_at = now(),
          last_error = NULL
      WHERE id = v_ev.id;
      v_processed := v_processed + 1;
    EXCEPTION WHEN OTHERS THEN
      UPDATE public.domain_events
      SET attempts = attempts + 1,
          status = CASE WHEN attempts + 1 >= 3 THEN 'dead_letter' ELSE 'retry' END,
          next_retry_at = now() + interval '5 minutes',
          last_error = SQLERRM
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
  IF NOT private.is_super_admin() THEN
    RAISE EXCEPTION 'Super Admin required' USING ERRCODE = '42501';
  END IF;

  UPDATE public.domain_events
  SET status = 'pending',
      attempts = 0,
      next_retry_at = now(),
      last_error = NULL
  WHERE id = p_event_id;

  RETURN public.process_pending_domain_events(10);
END;
$$;

-- =============================================================================
-- 8. SCHEDULED MAINTENANCE HELPERS & UPGRADED DASHBOARD SUMMARY
-- =============================================================================
CREATE OR REPLACE FUNCTION public.run_daily_expiry_check()
RETURNS int
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_count int := 0;
BEGIN
  WITH expired_rows AS (
    UPDATE public.college_settings
    SET status = 'expired', updated_at = now()
    WHERE status = 'active'
      AND (
        (plan = 'trial' AND trial_ends_at IS NOT NULL AND trial_ends_at < now())
        OR (subscription_ends_at IS NOT NULL AND subscription_ends_at < now())
      )
    RETURNING college_id
  )
  SELECT COUNT(*)::int INTO v_count FROM expired_rows;
  RETURN v_count;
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

  -- Reconcile attendance_summary totals
  INSERT INTO public.attendance_summary (college_id, student_id, subject_id, total_sessions, present_count, late_count, excused_count, percentage)
  SELECT
    ases.college_id,
    ar.student_id,
    ases.subject_id,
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
  GROUP BY ases.college_id, ar.student_id, ases.subject_id
  ON CONFLICT (student_id, subject_id) DO UPDATE
    SET total_sessions = EXCLUDED.total_sessions,
        present_count = EXCLUDED.present_count,
        late_count = EXCLUDED.late_count,
        excused_count = EXCLUDED.excused_count,
        percentage = EXCLUDED.percentage,
        updated_at = now();
END;
$$;

DO $$
BEGIN
  PERFORM cron.schedule('catalyst_daily_expiry', '15 0 * * *', 'SELECT public.run_daily_expiry_check();');
  PERFORM cron.schedule('catalyst_nightly_maintenance', '30 2 * * *', 'SELECT public.run_nightly_maintenance();');
  PERFORM cron.schedule('catalyst_outbox_events', '* * * * *', 'SELECT public.process_pending_domain_events(50);');
EXCEPTION WHEN OTHERS THEN
  NULL;
END $$;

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
  v_att_pct numeric := 100.0;
  v_latest_sgpa numeric;
BEGIN
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object('error', 'unauthenticated');
  END IF;

  SELECT COUNT(*)::int INTO v_unread FROM public.notifications WHERE user_id = v_uid AND is_read = false;

  IF v_role = 'super_admin' THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'pending_domain_events', (SELECT COUNT(*)::int FROM public.domain_events WHERE status IN ('pending','retry')),
      'dead_letter_events', (SELECT COUNT(*)::int FROM public.domain_events WHERE status = 'dead_letter')
    );
  ELSIF v_role = 'college_admin' AND v_college IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'total_students', (SELECT COUNT(*)::int FROM public.students WHERE college_id = v_college AND is_active = true),
      'total_faculty', (SELECT COUNT(*)::int FROM public.faculty WHERE college_id = v_college AND is_active = true),
      'total_classes', (SELECT COUNT(*)::int FROM public.classes WHERE college_id = v_college),
      'total_sections', (SELECT COUNT(*)::int FROM public.sections WHERE college_id = v_college),
      'published_exams', (SELECT COUNT(*)::int FROM public.exams WHERE college_id = v_college AND is_published = true),
      'pending_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE college_id = v_college AND status = 'pending'),
      'pending_marks_validation', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE college_id = v_college AND status = 'submitted'),
      'pending_corrections', (SELECT COUNT(*)::int FROM public.attendance_corrections WHERE college_id = v_college AND status = 'pending'),
      'pending_revaluations', (SELECT COUNT(*)::int FROM public.revaluation_requests WHERE college_id = v_college AND status = 'pending'),
      'total_fee_dues', (SELECT COALESCE(SUM(GREATEST(0, assigned_amount - discount_amount - paid_amount)), 0) FROM public.fee_allocations WHERE college_id = v_college AND status IN ('unpaid','partial')),
      'students_without_enrollment', (SELECT COUNT(*)::int FROM public.students st WHERE st.college_id = v_college AND st.is_active = true AND NOT EXISTS (SELECT 1 FROM public.class_enrollments ce WHERE ce.student_id = st.id AND ce.status = 'active')),
      'setup_step', (SELECT setup_step FROM public.colleges WHERE id = v_college)
    );
  ELSIF v_role = 'faculty' AND v_college IS NOT NULL THEN
    v_payload := jsonb_build_object(
      'unread_notifications', v_unread,
      'today_periods', (SELECT COUNT(*)::int FROM public.timetables WHERE faculty_id = v_fac AND is_active = true AND day_of_week = EXTRACT(ISODOW FROM CURRENT_DATE)::int),
      'assigned_subjects', (SELECT COUNT(*)::int FROM public.teaching_assignments WHERE faculty_id = v_fac),
      'pending_student_leaves', (SELECT COUNT(*)::int FROM public.leave_requests WHERE college_id = v_college AND applicant_role = 'student' AND status = 'pending'),
      'draft_marks', (SELECT COUNT(DISTINCT exam_subject_id)::int FROM public.exam_marks WHERE college_id = v_college AND entered_by = v_uid AND status = 'draft'),
      'sessions_taken_today', (SELECT COUNT(*)::int FROM public.attendance_sessions WHERE faculty_id = v_fac AND session_date = CURRENT_DATE)
    );
  ELSIF v_role = 'student' AND v_stu IS NOT NULL THEN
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
      'shortage_subjects', (SELECT COUNT(*)::int FROM public.attendance_summary asum JOIN public.colleges col ON col.id = asum.college_id WHERE asum.student_id = v_stu AND asum.percentage < col.attendance_threshold_pct),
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
-- 9. LEAST-PRIVILEGE RPC PERMISSIONS
-- =============================================================================
REVOKE ALL ON FUNCTION public.request_attendance_correction(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.decide_attendance_correction(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.submit_revaluation_request(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.decide_revaluation(uuid, text, numeric, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.discard_omr_scan(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.recompute_omr_scores(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.broadcast_platform_announcement(text, text, uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.process_pending_domain_events(int) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.retry_domain_event(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.run_daily_expiry_check() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.run_nightly_maintenance() FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.request_attendance_correction(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.decide_attendance_correction(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.submit_revaluation_request(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.decide_revaluation(uuid, text, numeric, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.discard_omr_scan(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.recompute_omr_scores(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.broadcast_platform_announcement(text, text, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.process_pending_domain_events(int) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.retry_domain_event(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.run_daily_expiry_check() TO service_role;
GRANT EXECUTE ON FUNCTION public.run_nightly_maintenance() TO service_role;
