-- Catalyst Migration 0005: Exams, Results, OMR & AI Exam Prep
-- Implements: grading_schemes, exams, exam_subjects, exam_marks,
--             omr_templates, omr_scans, ai_study_sessions.
-- Enforces: tenant isolation via college_id, RLS for Admin/Faculty/Student.

-- 1. GRADING SCHEMES
CREATE TABLE IF NOT EXISTS public.grading_schemes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., 'B.Tech 10-Point CGPA'
    rules_json JSONB NOT NULL DEFAULT '[]'::jsonb, -- [{min: 90, max: 100, grade: 'O', points: 10}]
    is_default BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT grading_schemes_unique_name UNIQUE (college_id, name)
);

CREATE INDEX IF NOT EXISTS idx_grading_schemes_college ON public.grading_schemes(college_id);

-- 2. EXAMS
CREATE TABLE IF NOT EXISTS public.exams (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    academic_year_id UUID NOT NULL REFERENCES public.academic_years(id) ON DELETE CASCADE,
    term_id UUID NOT NULL REFERENCES public.terms(id) ON DELETE CASCADE,
    grading_scheme_id UUID REFERENCES public.grading_schemes(id) ON DELETE SET NULL,
    name TEXT NOT NULL, -- e.g., 'Mid-Term 1', 'End Semester Exam'
    exam_type TEXT NOT NULL DEFAULT 'internal' CHECK (exam_type IN ('internal', 'external', 'quiz', 'omr')),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_published BOOLEAN NOT NULL DEFAULT false,
    published_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT exams_dates_check CHECK (end_date >= start_date)
);

CREATE INDEX IF NOT EXISTS idx_exams_college ON public.exams(college_id, term_id);

-- 3. EXAM SUBJECTS (Schedule & Max Marks per Subject/Section)
CREATE TABLE IF NOT EXISTS public.exam_subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    exam_id UUID NOT NULL REFERENCES public.exams(id) ON DELETE CASCADE,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    section_id UUID NOT NULL REFERENCES public.sections(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    exam_date DATE NOT NULL,
    max_marks NUMERIC(5, 2) NOT NULL DEFAULT 100.0,
    pass_marks NUMERIC(5, 2) NOT NULL DEFAULT 35.0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT exam_subjects_unique UNIQUE (exam_id, subject_id, section_id)
);

CREATE INDEX IF NOT EXISTS idx_exam_subjects_exam ON public.exam_subjects(exam_id);

-- 4. EXAM MARKS
CREATE TABLE IF NOT EXISTS public.exam_marks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    exam_subject_id UUID NOT NULL REFERENCES public.exam_subjects(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    marks_obtained NUMERIC(5, 2),
    is_absent BOOLEAN NOT NULL DEFAULT false,
    grade TEXT,
    grade_points NUMERIC(4, 2),
    remarks TEXT,
    entered_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT exam_marks_unique UNIQUE (exam_subject_id, student_id)
);

CREATE INDEX IF NOT EXISTS idx_exam_marks_student ON public.exam_marks(student_id);
CREATE INDEX IF NOT EXISTS idx_exam_marks_subject ON public.exam_marks(exam_subject_id);

-- 5. OMR TEMPLATES
CREATE TABLE IF NOT EXISTS public.omr_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., 'Catalyst 50-Q Standard'
    question_count INT NOT NULL CHECK (question_count IN (20, 50, 100)),
    answer_key_json JSONB NOT NULL DEFAULT '{}'::jsonb, -- { "1": "A", "2": "C", ... }
    template_spec_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_omr_templates_college ON public.omr_templates(college_id);

-- 6. OMR SCANS
CREATE TABLE IF NOT EXISTS public.omr_scans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    exam_subject_id UUID REFERENCES public.exam_subjects(id) ON DELETE SET NULL,
    template_id UUID NOT NULL REFERENCES public.omr_templates(id) ON DELETE RESTRICT,
    student_id UUID REFERENCES public.students(id) ON DELETE SET NULL,
    detected_pin TEXT,
    storage_path TEXT NOT NULL,
    score NUMERIC(5, 2),
    responses_json JSONB DEFAULT '{}'::jsonb,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processed', 'failed', 'verified')),
    error_message TEXT,
    scanned_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_omr_scans_college ON public.omr_scans(college_id, status);

-- 7. AI STUDY SESSIONS (Student AI Exam Prep + Daily Rate Limit Tracking)
CREATE TABLE IF NOT EXISTS public.ai_study_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    prompt TEXT NOT NULL,
    response_markdown TEXT NOT NULL,
    tokens_used INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ai_study_student_date ON public.ai_study_sessions(student_id, created_at DESC);

-- -----------------------------------------------------------------------------
-- ROW LEVEL SECURITY (RLS) POLICIES
-- -----------------------------------------------------------------------------

ALTER TABLE public.grading_schemes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_marks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.omr_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.omr_scans ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_study_sessions ENABLE ROW LEVEL SECURITY;

-- Grading Schemes
CREATE POLICY "college_admin_all_grading_schemes" ON public.grading_schemes
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_grading_schemes" ON public.grading_schemes
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- Exams
CREATE POLICY "college_admin_all_exams" ON public.exams
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_exams" ON public.exams
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- Exam Subjects
CREATE POLICY "college_admin_all_exam_subjects" ON public.exam_subjects
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_exam_subjects" ON public.exam_subjects
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- Exam Marks
CREATE POLICY "college_admin_all_exam_marks" ON public.exam_marks
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_manage_exam_marks" ON public.exam_marks
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'faculty'
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'faculty'
    );

CREATE POLICY "students_select_published_marks" ON public.exam_marks
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
        AND exam_subject_id IN (
            SELECT es.id FROM public.exam_subjects es
            JOIN public.exams e ON e.id = es.exam_id
            WHERE e.is_published = true
        )
    );

-- OMR Templates & Scans
CREATE POLICY "staff_manage_omr_templates" ON public.omr_templates
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('college_admin', 'faculty')
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('college_admin', 'faculty')
    );

CREATE POLICY "staff_manage_omr_scans" ON public.omr_scans
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('college_admin', 'faculty')
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('college_admin', 'faculty')
    );

-- AI Study Sessions
CREATE POLICY "students_manage_own_ai_sessions" ON public.ai_study_sessions
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    );
