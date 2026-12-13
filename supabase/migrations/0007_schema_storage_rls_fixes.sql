-- Catalyst Migration 0007: Complete Tier 1 & Core Tier 2 Schema, Storage Buckets, Security & Performance Fixes
-- Safe, additive, idempotent on existing project data.

-- =============================================================================
-- 1. SECURITY & LINTER FIXES ON EXISTING OBJECTS
-- =============================================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_proc p
    JOIN pg_namespace n ON n.oid = p.pronamespace
    WHERE n.nspname = 'public' AND p.proname = 'rls_auto_enable'
  ) THEN
    REVOKE EXECUTE ON FUNCTION public.rls_auto_enable() FROM PUBLIC, anon, authenticated;
  END IF;
END $$;

DROP POLICY IF EXISTS auth_attempts_deny_all ON public.auth_attempts;
CREATE POLICY auth_attempts_deny_all ON public.auth_attempts
  FOR ALL TO anon, authenticated
  USING (false)
  WITH CHECK (false);

-- Remove unsafe anon table scan on issued_certificates (public QR verify uses RPC/Edge Function)
DROP POLICY IF EXISTS public_verify_certificates ON public.issued_certificates;

-- =============================================================================
-- 2. COVERING INDEXES FOR FOREIGN KEYS (Fixes Supabase unindexed_foreign_keys)
-- =============================================================================
CREATE INDEX IF NOT EXISTS idx_ai_study_college ON public.ai_study_sessions(college_id);
CREATE INDEX IF NOT EXISTS idx_ai_study_subject ON public.ai_study_sessions(subject_id);
CREATE INDEX IF NOT EXISTS idx_announcement_reads_profile ON public.announcement_reads(profile_id);
CREATE INDEX IF NOT EXISTS idx_announcements_published_by ON public.announcements(published_by);
CREATE INDEX IF NOT EXISTS idx_attendance_records_college ON public.attendance_records(college_id);
CREATE INDEX IF NOT EXISTS idx_attendance_records_marked_by ON public.attendance_records(marked_by);
CREATE INDEX IF NOT EXISTS idx_attendance_sessions_college ON public.attendance_sessions(college_id);
CREATE INDEX IF NOT EXISTS idx_attendance_sessions_subject ON public.attendance_sessions(subject_id);
CREATE INDEX IF NOT EXISTS idx_attendance_sessions_timetable ON public.attendance_sessions(timetable_id);
CREATE INDEX IF NOT EXISTS idx_class_enrollments_acad_year ON public.class_enrollments(academic_year_id);
CREATE INDEX IF NOT EXISTS idx_classes_acad_year ON public.classes(academic_year_id);
CREATE INDEX IF NOT EXISTS idx_exam_marks_college ON public.exam_marks(college_id);
CREATE INDEX IF NOT EXISTS idx_exam_marks_entered_by ON public.exam_marks(entered_by);
CREATE INDEX IF NOT EXISTS idx_exam_subjects_college ON public.exam_subjects(college_id);
CREATE INDEX IF NOT EXISTS idx_exam_subjects_section ON public.exam_subjects(section_id);
CREATE INDEX IF NOT EXISTS idx_exam_subjects_subject ON public.exam_subjects(subject_id);
CREATE INDEX IF NOT EXISTS idx_exams_acad_year ON public.exams(academic_year_id);
CREATE INDEX IF NOT EXISTS idx_exams_grading_scheme ON public.exams(grading_scheme_id);
CREATE INDEX IF NOT EXISTS idx_exams_term ON public.exams(term_id);
CREATE INDEX IF NOT EXISTS idx_fee_payments_collected_by ON public.fee_payments(collected_by);
CREATE INDEX IF NOT EXISTS idx_fee_structures_acad_year ON public.fee_structures(academic_year_id);
CREATE INDEX IF NOT EXISTS idx_fee_structures_program ON public.fee_structures(program_id);
CREATE INDEX IF NOT EXISTS idx_import_jobs_created_by ON public.import_jobs(created_by);
CREATE INDEX IF NOT EXISTS idx_issued_certs_issued_by ON public.issued_certificates(issued_by);
CREATE INDEX IF NOT EXISTS idx_issued_certs_template ON public.issued_certificates(template_id);
CREATE INDEX IF NOT EXISTS idx_leave_requests_reviewed_by ON public.leave_requests(reviewed_by);
CREATE INDEX IF NOT EXISTS idx_omr_scans_exam_subj ON public.omr_scans(exam_subject_id);
CREATE INDEX IF NOT EXISTS idx_omr_scans_scanned_by ON public.omr_scans(scanned_by);
CREATE INDEX IF NOT EXISTS idx_omr_scans_student ON public.omr_scans(student_id);
CREATE INDEX IF NOT EXISTS idx_omr_scans_template ON public.omr_scans(template_id);
CREATE INDEX IF NOT EXISTS idx_student_docs_verified_by ON public.student_documents(verified_by);
CREATE INDEX IF NOT EXISTS idx_teaching_assignments_term ON public.teaching_assignments(term_id);
CREATE INDEX IF NOT EXISTS idx_timetables_room ON public.timetables(room_id);
CREATE INDEX IF NOT EXISTS idx_timetables_slot ON public.timetables(slot_id);
CREATE INDEX IF NOT EXISTS idx_timetables_subject ON public.timetables(subject_id);
CREATE INDEX IF NOT EXISTS idx_timetables_term ON public.timetables(term_id);

-- =============================================================================
-- 3. ENHANCE EXISTING TABLES (Colleges, Settings, Exams, Marks, OMR)
-- =============================================================================
ALTER TABLE public.colleges
  ADD COLUMN IF NOT EXISTS timezone text NOT NULL DEFAULT 'Asia/Kolkata',
  ADD COLUMN IF NOT EXISTS branding_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  ADD COLUMN IF NOT EXISTS setup_step integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS setup_completed_at timestamptz;

ALTER TABLE public.college_settings
  ADD COLUMN IF NOT EXISTS working_days integer[] NOT NULL DEFAULT ARRAY[1,2,3,4,5,6],
  ADD COLUMN IF NOT EXISTS period_count integer NOT NULL DEFAULT 7,
  ADD COLUMN IF NOT EXISTS period_timings_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS omr_auto_validate boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS leave_approval_levels integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS session_timeout_minutes integer NOT NULL DEFAULT 60,
  ADD COLUMN IF NOT EXISTS subscription_ends_at timestamptz;

ALTER TABLE public.exams
  ADD COLUMN IF NOT EXISTS class_id uuid REFERENCES public.classes(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'draft',
  ADD COLUMN IF NOT EXISTS created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL;

ALTER TABLE public.exams DROP CONSTRAINT IF EXISTS exams_status_check;
ALTER TABLE public.exams ADD CONSTRAINT exams_status_check
  CHECK (status IN ('draft','scheduled','ongoing','marking','validation','published','closed'));

UPDATE public.exams SET status = CASE WHEN is_published THEN 'published' ELSE 'draft' END
WHERE status = 'draft' AND is_published = true;

CREATE INDEX IF NOT EXISTS idx_exams_class_id ON public.exams(class_id) WHERE class_id IS NOT NULL;

ALTER TABLE public.exam_marks
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'draft',
  ADD COLUMN IF NOT EXISTS source text NOT NULL DEFAULT 'manual',
  ADD COLUMN IF NOT EXISTS omr_scan_id uuid REFERENCES public.omr_scans(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS validated_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS validated_at timestamptz,
  ADD COLUMN IF NOT EXISTS return_comment text,
  ADD COLUMN IF NOT EXISTS edit_reason text;

ALTER TABLE public.exam_marks DROP CONSTRAINT IF EXISTS exam_marks_status_check;
ALTER TABLE public.exam_marks ADD CONSTRAINT exam_marks_status_check
  CHECK (status IN ('draft','submitted','validated','published'));

ALTER TABLE public.exam_marks DROP CONSTRAINT IF EXISTS exam_marks_source_check;
ALTER TABLE public.exam_marks ADD CONSTRAINT exam_marks_source_check
  CHECK (source IN ('manual','omr','import'));

CREATE INDEX IF NOT EXISTS idx_exam_marks_omr_scan ON public.exam_marks(omr_scan_id) WHERE omr_scan_id IS NOT NULL;

ALTER TABLE public.omr_templates ALTER COLUMN college_id DROP NOT NULL;
ALTER TABLE public.omr_templates
  ADD COLUMN IF NOT EXISTS option_count integer NOT NULL DEFAULT 4,
  ADD COLUMN IF NOT EXISTS pin_digits integer NOT NULL DEFAULT 10,
  ADD COLUMN IF NOT EXISTS set_options text[] NOT NULL DEFAULT ARRAY['A','B','C','D'],
  ADD COLUMN IF NOT EXISTS is_global boolean NOT NULL DEFAULT false;

-- =============================================================================
-- 4. NEW TIER 1 & CORE TIER 2 TABLES
-- =============================================================================

-- Curriculum & Syllabus
CREATE TABLE IF NOT EXISTS public.program_subjects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  program_id uuid NOT NULL REFERENCES public.programs(id) ON DELETE CASCADE,
  study_year integer NOT NULL CHECK (study_year > 0),
  term_number integer NOT NULL CHECK (term_number > 0),
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  is_elective boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, program_id, study_year, term_number, subject_id)
);
CREATE INDEX IF NOT EXISTS idx_program_subjects_prog ON public.program_subjects(college_id, program_id);
CREATE INDEX IF NOT EXISTS idx_program_subjects_subj ON public.program_subjects(subject_id);

CREATE TABLE IF NOT EXISTS public.syllabus_units (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  unit_number integer NOT NULL CHECK (unit_number > 0),
  title text NOT NULL,
  topics_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  hours integer NOT NULL DEFAULT 8 CHECK (hours > 0),
  learning_outcomes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (subject_id, unit_number)
);
CREATE INDEX IF NOT EXISTS idx_syllabus_units_college_subj ON public.syllabus_units(college_id, subject_id);

-- Holidays, Calendar Events & Substitutions
CREATE TABLE IF NOT EXISTS public.holidays (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  holiday_date date NOT NULL,
  title text NOT NULL,
  holiday_type text NOT NULL DEFAULT 'college' CHECK (holiday_type IN ('public','college','exam_prep')),
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, holiday_date)
);
CREATE INDEX IF NOT EXISTS idx_holidays_college_date ON public.holidays(college_id, holiday_date);

CREATE TABLE IF NOT EXISTS public.academic_calendar_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  term_id uuid REFERENCES public.terms(id) ON DELETE SET NULL,
  title text NOT NULL,
  description text,
  start_at timestamptz NOT NULL,
  end_at timestamptz NOT NULL,
  event_type text NOT NULL DEFAULT 'event' CHECK (event_type IN ('holiday','exam_period','event','deadline')),
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_calendar_events_college ON public.academic_calendar_events(college_id, start_at);

CREATE TABLE IF NOT EXISTS public.timetable_substitutions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  timetable_id uuid NOT NULL REFERENCES public.timetables(id) ON DELETE CASCADE,
  sub_date date NOT NULL,
  original_faculty_id uuid NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
  substitute_faculty_id uuid NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
  reason text,
  status text NOT NULL DEFAULT 'assigned' CHECK (status IN ('pending','assigned','completed','cancelled')),
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (timetable_id, sub_date)
);
CREATE INDEX IF NOT EXISTS idx_substitutions_college_date ON public.timetable_substitutions(college_id, sub_date);
CREATE INDEX IF NOT EXISTS idx_substitutions_sub_fac ON public.timetable_substitutions(substitute_faculty_id);

-- Attendance Summary & Corrections
CREATE TABLE IF NOT EXISTS public.attendance_summary (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  total_sessions integer NOT NULL DEFAULT 0,
  present_count integer NOT NULL DEFAULT 0,
  late_count integer NOT NULL DEFAULT 0,
  excused_count integer NOT NULL DEFAULT 0,
  percentage numeric(5,2) NOT NULL DEFAULT 0.00,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (student_id, subject_id)
);
CREATE INDEX IF NOT EXISTS idx_att_summary_college_stu ON public.attendance_summary(college_id, student_id);
CREATE INDEX IF NOT EXISTS idx_att_summary_subj ON public.attendance_summary(subject_id);

CREATE TABLE IF NOT EXISTS public.attendance_corrections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  record_id uuid NOT NULL REFERENCES public.attendance_records(id) ON DELETE CASCADE,
  requested_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  old_status text NOT NULL,
  new_status text NOT NULL CHECK (new_status IN ('present','absent','late','excused')),
  reason text NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
  reviewed_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  review_comment text,
  reviewed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_att_corr_college_status ON public.attendance_corrections(college_id, status);
CREATE INDEX IF NOT EXISTS idx_att_corr_record ON public.attendance_corrections(record_id);

-- Results, Hall Tickets & Revaluation
CREATE TABLE IF NOT EXISTS public.results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  exam_id uuid NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
  term_id uuid NOT NULL REFERENCES public.terms(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  version integer NOT NULL DEFAULT 1,
  total_marks numeric(8,2) NOT NULL DEFAULT 0,
  max_total numeric(8,2) NOT NULL DEFAULT 0,
  percentage numeric(5,2) NOT NULL DEFAULT 0,
  grade text,
  sgpa numeric(4,2),
  cgpa numeric(4,2),
  rank_in_class integer,
  verdict text NOT NULL DEFAULT 'pass' CHECK (verdict IN ('pass','fail','withheld','absent')),
  report_card_path text,
  published_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (exam_id, student_id, version)
);
CREATE INDEX IF NOT EXISTS idx_results_college_stu ON public.results(college_id, student_id);
CREATE INDEX IF NOT EXISTS idx_results_term ON public.results(term_id);

CREATE TABLE IF NOT EXISTS public.result_subjects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  result_id uuid NOT NULL REFERENCES public.results(id) ON DELETE CASCADE,
  exam_subject_id uuid NOT NULL REFERENCES public.exam_subjects(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  marks_obtained numeric(6,2),
  max_marks numeric(6,2) NOT NULL,
  pass_marks numeric(6,2) NOT NULL,
  grade text,
  grade_points numeric(4,2),
  is_absent boolean NOT NULL DEFAULT false,
  passed boolean NOT NULL DEFAULT false
);
CREATE INDEX IF NOT EXISTS idx_result_subjects_result ON public.result_subjects(result_id);
CREATE INDEX IF NOT EXISTS idx_result_subjects_college ON public.result_subjects(college_id);

CREATE TABLE IF NOT EXISTS public.hall_tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  exam_id uuid NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  ticket_no text NOT NULL,
  file_path text,
  blocked_reason text,
  issued_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (college_id, exam_id, student_id)
);
CREATE INDEX IF NOT EXISTS idx_hall_tickets_stu ON public.hall_tickets(student_id);

CREATE TABLE IF NOT EXISTS public.revaluation_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  exam_subject_id uuid NOT NULL REFERENCES public.exam_subjects(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  reason text NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
  old_marks numeric(6,2),
  new_marks numeric(6,2),
  decided_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  decision_comment text,
  decided_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_reval_college_status ON public.revaluation_requests(college_id, status);
CREATE INDEX IF NOT EXISTS idx_reval_student ON public.revaluation_requests(student_id);

-- Question Banks, Question Papers, Model Papers & Quizzes
CREATE TABLE IF NOT EXISTS public.question_banks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  title text NOT NULL,
  visibility text NOT NULL DEFAULT 'college' CHECK (visibility IN ('private','department','college')),
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_qbanks_college_subj ON public.question_banks(college_id, subject_id);

CREATE TABLE IF NOT EXISTS public.questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  bank_id uuid NOT NULL REFERENCES public.question_banks(id) ON DELETE CASCADE,
  question_type text NOT NULL DEFAULT 'mcq' CHECK (question_type IN ('mcq','multi_select','true_false','short','long','numeric')),
  question_text text NOT NULL,
  options_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  correct_answer_json jsonb NOT NULL DEFAULT '""'::jsonb,
  explanation text,
  marks numeric(5,2) NOT NULL DEFAULT 1.0,
  difficulty text NOT NULL DEFAULT 'medium' CHECK (difficulty IN ('easy','medium','hard')),
  topic text,
  unit_id uuid REFERENCES public.syllabus_units(id) ON DELETE SET NULL,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_questions_bank ON public.questions(bank_id);
CREATE INDEX IF NOT EXISTS idx_questions_college ON public.questions(college_id);

CREATE TABLE IF NOT EXISTS public.question_papers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  class_id uuid REFERENCES public.classes(id) ON DELETE SET NULL,
  exam_subject_id uuid REFERENCES public.exam_subjects(id) ON DELETE SET NULL,
  title text NOT NULL,
  kind text NOT NULL DEFAULT 'normal' CHECK (kind IN ('normal','omr')),
  duration_minutes integer NOT NULL DEFAULT 180,
  total_marks numeric(6,2) NOT NULL DEFAULT 100,
  instructions text,
  sections_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  sets_count integer NOT NULL DEFAULT 1 CHECK (sets_count BETWEEN 1 AND 4),
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','ready','used')),
  version integer NOT NULL DEFAULT 1,
  pdf_path text,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_qpapers_college_subj ON public.question_papers(college_id, subject_id);

CREATE TABLE IF NOT EXISTS public.model_papers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  class_id uuid NOT NULL REFERENCES public.classes(id) ON DELETE CASCADE,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  academic_year text,
  title text NOT NULL,
  file_path text NOT NULL,
  visibility text NOT NULL DEFAULT 'students' CHECK (visibility IN ('students','faculty_only')),
  uploaded_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  download_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_model_papers_college_cls ON public.model_papers(college_id, class_id, subject_id);

CREATE TABLE IF NOT EXISTS public.quizzes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  class_id uuid REFERENCES public.classes(id) ON DELETE SET NULL,
  section_id uuid REFERENCES public.sections(id) ON DELETE SET NULL,
  subject_id uuid NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
  title text NOT NULL,
  duration_minutes integer NOT NULL DEFAULT 15 CHECK (duration_minutes > 0),
  max_attempts integer NOT NULL DEFAULT 1 CHECK (max_attempts > 0),
  shuffle_questions boolean NOT NULL DEFAULT true,
  shuffle_options boolean NOT NULL DEFAULT false,
  result_mode text NOT NULL DEFAULT 'instant' CHECK (result_mode IN ('instant','delayed')),
  negative_marking numeric(4,2) NOT NULL DEFAULT 0.0,
  pass_percent numeric(5,2) NOT NULL DEFAULT 40.0,
  starts_at timestamptz,
  ends_at timestamptz,
  is_published boolean NOT NULL DEFAULT false,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_quizzes_college_sec ON public.quizzes(college_id, section_id, is_published);

CREATE TABLE IF NOT EXISTS public.quiz_questions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  quiz_id uuid NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  question_id uuid REFERENCES public.questions(id) ON DELETE SET NULL,
  question_snapshot_json jsonb NOT NULL,
  order_index integer NOT NULL,
  marks numeric(5,2) NOT NULL DEFAULT 1.0
);
CREATE INDEX IF NOT EXISTS idx_quiz_questions_quiz ON public.quiz_questions(quiz_id, order_index);

CREATE TABLE IF NOT EXISTS public.quiz_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  quiz_id uuid NOT NULL REFERENCES public.quizzes(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  attempt_no integer NOT NULL DEFAULT 1,
  started_at timestamptz NOT NULL DEFAULT now(),
  submitted_at timestamptz,
  auto_submitted boolean NOT NULL DEFAULT false,
  score numeric(6,2),
  max_score numeric(6,2),
  status text NOT NULL DEFAULT 'in_progress' CHECK (status IN ('in_progress','submitted','graded')),
  UNIQUE (quiz_id, student_id, attempt_no)
);
CREATE INDEX IF NOT EXISTS idx_quiz_attempts_stu ON public.quiz_attempts(college_id, student_id);

CREATE TABLE IF NOT EXISTS public.quiz_answers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  attempt_id uuid NOT NULL REFERENCES public.quiz_attempts(id) ON DELETE CASCADE,
  quiz_question_id uuid NOT NULL REFERENCES public.quiz_questions(id) ON DELETE CASCADE,
  selected_answer_json jsonb,
  is_correct boolean,
  marks_awarded numeric(5,2),
  UNIQUE (attempt_id, quiz_question_id)
);
CREATE INDEX IF NOT EXISTS idx_quiz_answers_attempt ON public.quiz_answers(attempt_id);

-- OMR Extended Tables
CREATE TABLE IF NOT EXISTS public.omr_exams (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  exam_subject_id uuid UNIQUE NOT NULL REFERENCES public.exam_subjects(id) ON DELETE CASCADE,
  question_paper_id uuid REFERENCES public.question_papers(id) ON DELETE SET NULL,
  template_id uuid NOT NULL REFERENCES public.omr_templates(id) ON DELETE RESTRICT,
  answer_keys_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  marking_scheme_json jsonb NOT NULL DEFAULT '{"correct": 1.0, "wrong": 0.0, "blank": 0.0, "multi_mark": "wrong"}'::jsonb,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft','active','closed')),
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_omr_exams_college ON public.omr_exams(college_id);

CREATE TABLE IF NOT EXISTS public.omr_scan_batches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  omr_exam_id uuid NOT NULL REFERENCES public.omr_exams(id) ON DELETE CASCADE,
  started_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  total_count integer NOT NULL DEFAULT 0,
  matched_count integer NOT NULL DEFAULT 0,
  not_found_count integer NOT NULL DEFAULT 0,
  flagged_count integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_omr_batches_exam ON public.omr_scan_batches(college_id, omr_exam_id);

ALTER TABLE public.omr_scans
  ADD COLUMN IF NOT EXISTS batch_id uuid REFERENCES public.omr_scan_batches(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS omr_exam_id uuid REFERENCES public.omr_exams(id) ON DELETE CASCADE,
  ADD COLUMN IF NOT EXISTS detected_set text,
  ADD COLUMN IF NOT EXISTS flags_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS confidence_score numeric(4,3),
  ADD COLUMN IF NOT EXISTS processing_ms integer;

ALTER TABLE public.omr_scans DROP CONSTRAINT IF EXISTS omr_scans_status_check;
ALTER TABLE public.omr_scans ADD CONSTRAINT omr_scans_status_check
  CHECK (status IN ('queued','pending','processing','processed','matched','not_found','flagged','duplicate','error','failed','approved','rejected','verified'));

CREATE INDEX IF NOT EXISTS idx_omr_scans_omr_exam ON public.omr_scans(omr_exam_id, status);
CREATE INDEX IF NOT EXISTS idx_omr_scans_batch ON public.omr_scans(batch_id) WHERE batch_id IS NOT NULL;

CREATE TABLE IF NOT EXISTS public.omr_results (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  scan_id uuid UNIQUE NOT NULL REFERENCES public.omr_scans(id) ON DELETE CASCADE,
  omr_exam_id uuid NOT NULL REFERENCES public.omr_exams(id) ON DELETE CASCADE,
  student_id uuid NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
  correct_count integer NOT NULL DEFAULT 0,
  incorrect_count integer NOT NULL DEFAULT 0,
  unmarked_count integer NOT NULL DEFAULT 0,
  multi_count integer NOT NULL DEFAULT 0,
  total_score numeric(6,2) NOT NULL DEFAULT 0,
  per_question_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  pushed_to_marks boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (omr_exam_id, student_id)
);
CREATE INDEX IF NOT EXISTS idx_omr_results_college ON public.omr_results(college_id, omr_exam_id);

-- Notifications, Outbox & Impersonation Sessions
CREATE TABLE IF NOT EXISTS public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid REFERENCES public.colleges(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  category text NOT NULL DEFAULT 'general',
  title text NOT NULL,
  body text NOT NULL,
  data_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_read boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_notifications_user ON public.notifications(user_id, is_read, created_at DESC);

CREATE TABLE IF NOT EXISTS public.device_tokens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid REFERENCES public.colleges(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  token text NOT NULL,
  platform text NOT NULL CHECK (platform IN ('android','ios','web')),
  muted_categories text[] NOT NULL DEFAULT '{}',
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, token)
);

CREATE TABLE IF NOT EXISTS public.notification_rules (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  event_type text NOT NULL,
  target_roles text[] NOT NULL DEFAULT ARRAY['student'],
  send_push boolean NOT NULL DEFAULT true,
  send_in_app boolean NOT NULL DEFAULT true,
  is_enabled boolean NOT NULL DEFAULT true,
  UNIQUE (college_id, event_type)
);

CREATE TABLE IF NOT EXISTS public.domain_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  college_id uuid REFERENCES public.colleges(id) ON DELETE CASCADE,
  event_type text NOT NULL,
  payload_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','processing','processed','dead_letter')),
  attempts integer NOT NULL DEFAULT 0,
  next_retry_at timestamptz NOT NULL DEFAULT now(),
  last_error text,
  created_at timestamptz NOT NULL DEFAULT now(),
  processed_at timestamptz
);
CREATE INDEX IF NOT EXISTS idx_domain_events_status ON public.domain_events(status, next_retry_at);

CREATE TABLE IF NOT EXISTS public.impersonation_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
  reason text NOT NULL,
  read_only boolean NOT NULL DEFAULT true,
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '1 hour'),
  ended_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_impersonation_actor ON public.impersonation_sessions(actor_id, created_at DESC);

-- Seed 3 Global OMR Templates (if none exist yet)
INSERT INTO public.omr_templates (college_id, name, question_count, option_count, pin_digits, is_global, answer_key_json, template_spec_json)
SELECT NULL, 'Catalyst 20-Q Standard', 20, 4, 10, true, '{}'::jsonb, '{"pageDimensions":[1240,1754],"questions":20,"options":4,"pinDigits":10,"sets":["A","B","C","D"]}'::jsonb
WHERE NOT EXISTS (SELECT 1 FROM public.omr_templates WHERE is_global = true AND question_count = 20);

INSERT INTO public.omr_templates (college_id, name, question_count, option_count, pin_digits, is_global, answer_key_json, template_spec_json)
SELECT NULL, 'Catalyst 50-Q Standard', 50, 4, 10, true, '{}'::jsonb, '{"pageDimensions":[1240,1754],"questions":50,"options":4,"pinDigits":10,"sets":["A","B","C","D"]}'::jsonb
WHERE NOT EXISTS (SELECT 1 FROM public.omr_templates WHERE is_global = true AND question_count = 50);

INSERT INTO public.omr_templates (college_id, name, question_count, option_count, pin_digits, is_global, answer_key_json, template_spec_json)
SELECT NULL, 'Catalyst 100-Q Standard', 100, 4, 10, true, '{}'::jsonb, '{"pageDimensions":[1240,1754],"questions":100,"options":4,"pinDigits":10,"sets":["A","B","C","D"]}'::jsonb
WHERE NOT EXISTS (SELECT 1 FROM public.omr_templates WHERE is_global = true AND question_count = 100);

-- =============================================================================
-- 5. RLS FOR NEW TABLES & FIX SUPER_ADMIN + INITPLAN ON EXISTING TABLES
-- =============================================================================
ALTER TABLE public.program_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.syllabus_units ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.holidays ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.academic_calendar_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.timetable_substitutions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_summary ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_corrections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.result_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hall_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.revaluation_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.question_banks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.question_papers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.model_papers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.omr_exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.omr_scan_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.omr_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.device_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notification_rules ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.domain_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.impersonation_sessions ENABLE ROW LEVEL SECURITY;

-- Generic macro-like helper policies for college-scoped read + admin manage + super_admin read
DO $$
DECLARE
  t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'program_subjects', 'syllabus_units', 'holidays', 'academic_calendar_events',
    'timetable_substitutions', 'attendance_corrections', 'results', 'result_subjects',
    'hall_tickets', 'revaluation_requests', 'question_banks', 'questions',
    'question_papers', 'model_papers', 'quizzes', 'quiz_questions', 'quiz_attempts',
    'quiz_answers', 'omr_exams', 'omr_scan_batches', 'omr_results', 'notification_rules'
  ]
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS "sa_read_%s" ON public.%I;', t, t);
    EXECUTE format('CREATE POLICY "sa_read_%s" ON public.%I FOR SELECT TO authenticated USING ((SELECT private.is_super_admin()));', t, t);

    EXECUTE format('DROP POLICY IF EXISTS "ca_all_%s" ON public.%I;', t, t);
    EXECUTE format(
      'CREATE POLICY "ca_all_%s" ON public.%I FOR ALL TO authenticated
       USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND (SELECT private.is_college_admin(college_id)))
       WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND (SELECT private.is_college_admin(college_id)));',
      t, t
    );
  END LOOP;
END $$;

-- Specific read/write policies for college members
CREATE POLICY members_select_program_subjects ON public.program_subjects FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));
CREATE POLICY members_select_syllabus_units ON public.syllabus_units FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));
CREATE POLICY faculty_manage_syllabus_units ON public.syllabus_units FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY members_select_holidays ON public.holidays FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));
CREATE POLICY members_select_calendar_events ON public.academic_calendar_events FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));
CREATE POLICY staff_select_substitutions ON public.timetable_substitutions FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

-- Attendance Summary & Corrections
CREATE POLICY sa_read_att_summary ON public.attendance_summary FOR SELECT TO authenticated USING ((SELECT private.is_super_admin()));
CREATE POLICY ca_select_att_summary ON public.attendance_summary FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND (SELECT private.is_college_admin(college_id)));
CREATE POLICY faculty_select_att_summary ON public.attendance_summary FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_own_att_summary ON public.attendance_summary FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

CREATE POLICY faculty_manage_att_corrections ON public.attendance_corrections FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND requested_by = (SELECT auth.uid()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND requested_by = (SELECT auth.uid()));

-- Results, Hall Tickets & Revaluation
CREATE POLICY faculty_select_results ON public.results FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_own_results ON public.results FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));
CREATE POLICY faculty_select_result_subjects ON public.result_subjects FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_own_result_subjects ON public.result_subjects FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND result_id IN (SELECT id FROM public.results WHERE student_id = (SELECT private.current_user_student_id())));
CREATE POLICY student_select_own_hall_tickets ON public.hall_tickets FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));
CREATE POLICY student_manage_own_reval ON public.revaluation_requests FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));

-- Question Banks, Papers, Model Papers & Quizzes
CREATE POLICY faculty_manage_qbanks ON public.question_banks FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY faculty_manage_questions ON public.questions FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY faculty_manage_qpapers ON public.question_papers FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY faculty_manage_model_papers ON public.model_papers FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_model_papers ON public.model_papers FOR SELECT TO authenticated
  USING (
    NOT (SELECT private.is_blocked_by_maintenance(college_id))
    AND college_id = (SELECT private.current_user_college_id())
    AND visibility = 'students'
  );

CREATE POLICY faculty_manage_quizzes ON public.quizzes FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_published_quizzes ON public.quizzes FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND is_published = true);

CREATE POLICY faculty_manage_quiz_questions ON public.quiz_questions FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_published_quiz_questions ON public.quiz_questions FOR SELECT TO authenticated
  USING (
    NOT (SELECT private.is_blocked_by_maintenance(college_id))
    AND quiz_id IN (SELECT id FROM public.quizzes WHERE college_id = (SELECT private.current_user_college_id()) AND is_published = true)
  );

CREATE POLICY student_manage_own_quiz_attempts ON public.quiz_attempts FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND student_id = (SELECT private.current_user_student_id()));
CREATE POLICY faculty_select_quiz_attempts ON public.quiz_attempts FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

CREATE POLICY student_manage_own_quiz_answers ON public.quiz_answers FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND attempt_id IN (SELECT id FROM public.quiz_attempts WHERE student_id = (SELECT private.current_user_student_id())))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND attempt_id IN (SELECT id FROM public.quiz_attempts WHERE student_id = (SELECT private.current_user_student_id())));
CREATE POLICY faculty_select_quiz_answers ON public.quiz_answers FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

-- OMR Extended Policies
CREATE POLICY faculty_manage_omr_exams ON public.omr_exams FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY faculty_manage_omr_batches ON public.omr_scan_batches FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY faculty_manage_omr_results ON public.omr_results FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

-- Allow reading global OMR templates too
DROP POLICY IF EXISTS staff_manage_omr_templates ON public.omr_templates;
CREATE POLICY omr_templates_select_global ON public.omr_templates FOR SELECT TO authenticated
  USING (is_global = true OR (college_id IS NOT NULL AND college_id = (SELECT private.current_user_college_id()) AND NOT (SELECT private.is_blocked_by_maintenance(college_id))) OR (SELECT private.is_super_admin()));
CREATE POLICY omr_templates_manage_staff ON public.omr_templates FOR ALL TO authenticated
  USING ((SELECT private.is_super_admin()) OR (college_id IS NOT NULL AND NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) IN ('college_admin','faculty')))
  WITH CHECK ((SELECT private.is_super_admin()) OR (college_id IS NOT NULL AND NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) IN ('college_admin','faculty')));

-- Notifications, Device Tokens, Outbox, Impersonation
CREATE POLICY users_manage_own_notifications ON public.notifications FOR ALL TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));
CREATE POLICY users_manage_own_device_tokens ON public.device_tokens FOR ALL TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));
CREATE POLICY sa_all_domain_events ON public.domain_events FOR ALL TO authenticated
  USING ((SELECT private.is_super_admin()))
  WITH CHECK ((SELECT private.is_super_admin()));
CREATE POLICY sa_all_impersonation_sessions ON public.impersonation_sessions FOR ALL TO authenticated
  USING ((SELECT private.is_super_admin()))
  WITH CHECK ((SELECT private.is_super_admin()));

-- Fix Super Admin SELECT on existing Phase 3/4/5/6 tables + fix bare auth.uid() initplans
DO $$
DECLARE
  t text;
BEGIN
  FOREACH t IN ARRAY ARRAY[
    'timetable_slots', 'attendance_sessions', 'attendance_records', 'leave_requests',
    'grading_schemes', 'exams', 'exam_subjects', 'exam_marks', 'omr_scans',
    'ai_study_sessions', 'fee_structures', 'fee_allocations', 'fee_payments',
    'announcements', 'certificate_templates', 'issued_certificates'
  ]
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS "super_admin_select_%s" ON public.%I;', t, t);
    EXECUTE format('CREATE POLICY "super_admin_select_%s" ON public.%I FOR SELECT TO authenticated USING ((SELECT private.is_super_admin()));', t, t);
  END LOOP;
END $$;

-- Update existing policies that triggered auth_rls_initplan warnings to use (SELECT auth.uid()) and private helpers
DROP POLICY IF EXISTS members_select_academic_years ON public.academic_years;
CREATE POLICY members_select_academic_years ON public.academic_years FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_terms ON public.terms;
CREATE POLICY members_select_terms ON public.terms FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_departments ON public.departments;
CREATE POLICY members_select_departments ON public.departments FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_programs ON public.programs;
CREATE POLICY members_select_programs ON public.programs FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_classes ON public.classes;
CREATE POLICY members_select_classes ON public.classes FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_sections ON public.sections;
CREATE POLICY members_select_sections ON public.sections FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_rooms ON public.rooms;
CREATE POLICY members_select_rooms ON public.rooms FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_subjects ON public.subjects;
CREATE POLICY members_select_subjects ON public.subjects FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS faculty_select_self ON public.faculty;
DROP POLICY IF EXISTS members_select_faculty_directory ON public.faculty;
CREATE POLICY members_select_faculty_directory ON public.faculty FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS faculty_select_students ON public.students;
DROP POLICY IF EXISTS student_select_self ON public.students;
CREATE POLICY faculty_select_students ON public.students FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');
CREATE POLICY student_select_self ON public.students FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND profile_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS faculty_select_enrollments ON public.class_enrollments;
CREATE POLICY faculty_select_enrollments ON public.class_enrollments FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

DROP POLICY IF EXISTS faculty_select_assignments ON public.teaching_assignments;
CREATE POLICY faculty_select_assignments ON public.teaching_assignments FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

DROP POLICY IF EXISTS members_select_timetables ON public.timetables;
CREATE POLICY members_select_timetables ON public.timetables FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_timetable_slots ON public.timetable_slots;
CREATE POLICY members_select_timetable_slots ON public.timetable_slots FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS users_manage_own_leave_requests ON public.leave_requests;
CREATE POLICY users_manage_own_leave_requests ON public.leave_requests FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND applicant_id = (SELECT auth.uid()))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND applicant_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS faculty_approvers_view_leave_requests ON public.leave_requests;
CREATE POLICY faculty_approvers_view_leave_requests ON public.leave_requests FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

DROP POLICY IF EXISTS members_select_grading_schemes ON public.grading_schemes;
CREATE POLICY members_select_grading_schemes ON public.grading_schemes FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS members_select_exams ON public.exams;
CREATE POLICY members_select_exams ON public.exams FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));
CREATE POLICY faculty_manage_exams ON public.exams FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty' AND NOT is_published)
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

DROP POLICY IF EXISTS members_select_exam_subjects ON public.exam_subjects;
CREATE POLICY members_select_exam_subjects ON public.exam_subjects FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));
CREATE POLICY faculty_manage_exam_subjects ON public.exam_subjects FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty')
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

DROP POLICY IF EXISTS faculty_manage_exam_marks ON public.exam_marks;
CREATE POLICY faculty_manage_exam_marks ON public.exam_marks FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty' AND status IN ('draft','submitted'))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) = 'faculty');

DROP POLICY IF EXISTS staff_manage_omr_scans ON public.omr_scans;
CREATE POLICY staff_manage_omr_scans ON public.omr_scans FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) IN ('college_admin','faculty'))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) IN ('college_admin','faculty'));

DROP POLICY IF EXISTS members_select_fee_structures ON public.fee_structures;
CREATE POLICY members_select_fee_structures ON public.fee_structures FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS staff_manage_announcements ON public.announcements;
DROP POLICY IF EXISTS members_select_announcements ON public.announcements;
CREATE POLICY staff_manage_announcements ON public.announcements FOR ALL TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) IN ('college_admin','faculty'))
  WITH CHECK (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()) AND (SELECT private.current_user_role()) IN ('college_admin','faculty'));
CREATE POLICY members_select_announcements ON public.announcements FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

DROP POLICY IF EXISTS users_manage_own_announcement_reads ON public.announcement_reads;
CREATE POLICY users_manage_own_announcement_reads ON public.announcement_reads FOR ALL TO authenticated
  USING (profile_id = (SELECT auth.uid()))
  WITH CHECK (profile_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS members_select_cert_templates ON public.certificate_templates;
CREATE POLICY members_select_cert_templates ON public.certificate_templates FOR SELECT TO authenticated
  USING (NOT (SELECT private.is_blocked_by_maintenance(college_id)) AND college_id = (SELECT private.current_user_college_id()));

-- Grants on new tables
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
REVOKE ALL ON public.auth_attempts FROM anon, authenticated;
REVOKE UPDATE, DELETE ON public.audit_logs FROM anon, authenticated;

-- =============================================================================
-- 6. STORAGE BUCKETS & TENANT-SCOPED RLS POLICIES
-- =============================================================================
INSERT INTO storage.buckets (id, name, public, file_size_limit)
VALUES
  ('college-logos', 'college-logos', true, 2097152),
  ('profile-photos', 'profile-photos', false, 3145728),
  ('student-documents', 'student-documents', false, 10485760),
  ('model-papers', 'model-papers', false, 26214400),
  ('question-papers', 'question-papers', false, 15728640),
  ('omr-scans', 'omr-scans', false, 10485760),
  ('certificates', 'certificates', false, 5242880),
  ('import-files', 'import-files', false, 15728640),
  ('receipts', 'receipts', false, 5242880)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS catalyst_storage_select ON storage.objects;
DROP POLICY IF EXISTS catalyst_storage_insert ON storage.objects;
DROP POLICY IF EXISTS catalyst_storage_update ON storage.objects;
DROP POLICY IF EXISTS catalyst_storage_delete ON storage.objects;

CREATE POLICY catalyst_storage_select ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'college-logos'
    OR (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance((SELECT private.current_user_college_id())))
      AND (storage.foldername(name))[1] = (SELECT private.current_user_college_id())::text
    )
  );

CREATE POLICY catalyst_storage_insert ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance((SELECT private.current_user_college_id())))
      AND (storage.foldername(name))[1] = (SELECT private.current_user_college_id())::text
      AND (
        bucket_id = 'profile-photos'
        OR bucket_id = 'student-documents'
        OR (SELECT private.current_user_role()) IN ('college_admin', 'faculty')
      )
    )
  );

CREATE POLICY catalyst_storage_update ON storage.objects FOR UPDATE TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance((SELECT private.current_user_college_id())))
      AND (storage.foldername(name))[1] = (SELECT private.current_user_college_id())::text
      AND (SELECT private.current_user_role()) IN ('college_admin', 'faculty')
    )
  )
  WITH CHECK (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance((SELECT private.current_user_college_id())))
      AND (storage.foldername(name))[1] = (SELECT private.current_user_college_id())::text
      AND (SELECT private.current_user_role()) IN ('college_admin', 'faculty')
    )
  );

CREATE POLICY catalyst_storage_delete ON storage.objects FOR DELETE TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance((SELECT private.current_user_college_id())))
      AND (storage.foldername(name))[1] = (SELECT private.current_user_college_id())::text
      AND (SELECT private.current_user_role()) IN ('college_admin', 'faculty')
    )
  );

-- =============================================================================
-- 7. REALTIME PUBLICATION ADDITIONS
-- =============================================================================
DO $$
DECLARE
  rt text;
BEGIN
  FOREACH rt IN ARRAY ARRAY['notifications', 'omr_scans', 'attendance_summary', 'announcements']
  LOOP
    IF NOT EXISTS (
      SELECT 1 FROM pg_publication_tables
      WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = rt
    ) THEN
      EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I;', rt);
    END IF;
  END LOOP;
END $$;
