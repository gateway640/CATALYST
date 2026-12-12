-- Catalyst Migration 0003: Academic Structure & People Management
-- Implements: academic_years, terms, departments, programs, classes, sections, subjects,
--              rooms, teaching_assignments, faculty, faculty_permissions, students,
--              class_enrollments, student_documents, import_jobs.
-- Enforces: college quotas (max_students, max_faculty), tenant isolation via college_id,
--           cascade logic, RLS for College Admin / Faculty / Student, and indexing.

-- 1. ACADEMIC YEARS
CREATE TABLE IF NOT EXISTS public.academic_years (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., '2025-2026'
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_current BOOLEAN NOT NULL DEFAULT false,
    is_archived BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT academic_years_dates_check CHECK (end_date > start_date),
    CONSTRAINT academic_years_unique_name UNIQUE (college_id, name)
);

CREATE INDEX IF NOT EXISTS idx_academic_years_college ON public.academic_years(college_id, is_current);

-- 2. TERMS (Semesters / Trimesters)
CREATE TABLE IF NOT EXISTS public.terms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    academic_year_id UUID NOT NULL REFERENCES public.academic_years(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., 'Semester 1', 'Odd Semester'
    term_number INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_current BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT terms_unique_num UNIQUE (academic_year_id, term_number)
);

CREATE INDEX IF NOT EXISTS idx_terms_college ON public.terms(college_id, academic_year_id);

-- 3. DEPARTMENTS
CREATE TABLE IF NOT EXISTS public.departments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g. 'Computer Science & Engineering'
    code TEXT NOT NULL, -- e.g. 'CSE'
    hod_faculty_id UUID, -- Foreign key added after faculty table creation
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT departments_unique_code UNIQUE (college_id, code)
);

CREATE INDEX IF NOT EXISTS idx_departments_college ON public.departments(college_id);

-- 4. PROGRAMS (Degrees)
CREATE TABLE IF NOT EXISTS public.programs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    department_id UUID NOT NULL REFERENCES public.departments(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g. 'Bachelor of Technology'
    code TEXT NOT NULL, -- e.g. 'B.Tech'
    duration_years INT NOT NULL DEFAULT 4,
    total_semesters INT NOT NULL DEFAULT 8,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT programs_unique_code UNIQUE (department_id, code)
);

CREATE INDEX IF NOT EXISTS idx_programs_department ON public.programs(department_id);
CREATE INDEX IF NOT EXISTS idx_programs_college ON public.programs(college_id);

-- 5. CLASSES (Cohorts)
CREATE TABLE IF NOT EXISTS public.classes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    program_id UUID NOT NULL REFERENCES public.programs(id) ON DELETE RESTRICT,
    academic_year_id UUID NOT NULL REFERENCES public.academic_years(id) ON DELETE RESTRICT,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g. 'B.Tech CSE Year 3'
    year_number INT NOT NULL, -- 1, 2, 3, 4
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT classes_unique UNIQUE (program_id, academic_year_id, year_number)
);

CREATE INDEX IF NOT EXISTS idx_classes_college ON public.classes(college_id, academic_year_id);

-- 6. SECTIONS
CREATE TABLE IF NOT EXISTS public.sections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id UUID NOT NULL REFERENCES public.classes(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g. 'Section A', 'Section B'
    capacity INT NOT NULL DEFAULT 60,
    class_teacher_faculty_id UUID, -- FK linked after faculty table
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT sections_unique UNIQUE (class_id, name)
);

CREATE INDEX IF NOT EXISTS idx_sections_class ON public.sections(class_id);
CREATE INDEX IF NOT EXISTS idx_sections_college ON public.sections(college_id);

-- 7. ROOMS
CREATE TABLE IF NOT EXISTS public.rooms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g. 'Lab 3', 'Hall 101'
    building TEXT,
    floor INT,
    capacity INT NOT NULL DEFAULT 60,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT rooms_unique UNIQUE (college_id, name)
);

CREATE INDEX IF NOT EXISTS idx_rooms_college ON public.rooms(college_id);

-- 8. SUBJECTS
CREATE TABLE IF NOT EXISTS public.subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    department_id UUID NOT NULL REFERENCES public.departments(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g. 'Database Management Systems'
    code TEXT NOT NULL, -- e.g. 'CS301'
    type TEXT NOT NULL DEFAULT 'theory' CHECK (type IN ('theory', 'lab', 'project', 'elective')),
    credits NUMERIC(3, 1) NOT NULL DEFAULT 3.0,
    syllabus_summary TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT subjects_unique UNIQUE (college_id, code)
);

CREATE INDEX IF NOT EXISTS idx_subjects_department ON public.subjects(department_id);
CREATE INDEX IF NOT EXISTS idx_subjects_college ON public.subjects(college_id);

-- 9. FACULTY
CREATE TABLE IF NOT EXISTS public.faculty (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    department_id UUID NOT NULL REFERENCES public.departments(id) ON DELETE RESTRICT,
    employee_id TEXT NOT NULL,
    designation TEXT NOT NULL DEFAULT 'Assistant Professor',
    qualification TEXT,
    specialization TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT faculty_unique_emp UNIQUE (college_id, employee_id),
    CONSTRAINT faculty_unique_profile UNIQUE (profile_id)
);

CREATE INDEX IF NOT EXISTS idx_faculty_college ON public.faculty(college_id);
CREATE INDEX IF NOT EXISTS idx_faculty_dept ON public.faculty(department_id);
CREATE INDEX IF NOT EXISTS idx_faculty_profile ON public.faculty(profile_id);

-- Add deferred foreign keys for HOD and Class Teacher
ALTER TABLE public.departments 
    DROP CONSTRAINT IF EXISTS fk_departments_hod,
    ADD CONSTRAINT fk_departments_hod FOREIGN KEY (hod_faculty_id) REFERENCES public.faculty(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_departments_hod ON public.departments(hod_faculty_id);

ALTER TABLE public.sections 
    DROP CONSTRAINT IF EXISTS fk_sections_class_teacher,
    ADD CONSTRAINT fk_sections_class_teacher FOREIGN KEY (class_teacher_faculty_id) REFERENCES public.faculty(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_sections_class_teacher ON public.sections(class_teacher_faculty_id);

-- 10. FACULTY PERMISSIONS (HOD / Granular Delegation)
CREATE TABLE IF NOT EXISTS public.faculty_permissions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    faculty_id UUID NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    can_manage_timetables BOOLEAN NOT NULL DEFAULT false,
    can_manage_attendance_exceptions BOOLEAN NOT NULL DEFAULT false,
    can_manage_exams BOOLEAN NOT NULL DEFAULT false,
    can_publish_results BOOLEAN NOT NULL DEFAULT false,
    can_approve_leave BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT faculty_permissions_unique UNIQUE (faculty_id)
);

CREATE INDEX IF NOT EXISTS idx_faculty_permissions_college ON public.faculty_permissions(college_id);

-- 11. STUDENTS
CREATE TABLE IF NOT EXISTS public.students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    pin_number TEXT NOT NULL, -- e.g. '21031A0501'
    admission_number TEXT,
    date_of_birth DATE,
    gender TEXT CHECK (gender IN ('male', 'female', 'other', 'undisclosed')),
    blood_group TEXT,
    parent_name TEXT,
    parent_phone TEXT,
    parent_email TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT students_unique_pin UNIQUE (college_id, pin_number),
    CONSTRAINT students_unique_profile UNIQUE (profile_id)
);

CREATE INDEX IF NOT EXISTS idx_students_college ON public.students(college_id);
CREATE INDEX IF NOT EXISTS idx_students_pin ON public.students(college_id, pin_number);
CREATE INDEX IF NOT EXISTS idx_students_profile ON public.students(profile_id);

-- 12. CLASS ENROLLMENTS (Student -> Section in Academic Year)
CREATE TABLE IF NOT EXISTS public.class_enrollments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    section_id UUID NOT NULL REFERENCES public.sections(id) ON DELETE CASCADE,
    academic_year_id UUID NOT NULL REFERENCES public.academic_years(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    roll_number TEXT, -- Roll number inside section, e.g. '01', '02'
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'promoted', 'detained', 'transferred', 'graduated', 'dropped')),
    enrolled_at DATE NOT NULL DEFAULT CURRENT_DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT class_enrollment_unique UNIQUE (student_id, academic_year_id)
);

CREATE INDEX IF NOT EXISTS idx_enrollments_section ON public.class_enrollments(section_id, status);
CREATE INDEX IF NOT EXISTS idx_enrollments_student ON public.class_enrollments(student_id);
CREATE INDEX IF NOT EXISTS idx_enrollments_college ON public.class_enrollments(college_id);

-- 13. TEACHING ASSIGNMENTS (Faculty -> Subject -> Section)
CREATE TABLE IF NOT EXISTS public.teaching_assignments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    faculty_id UUID NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    section_id UUID NOT NULL REFERENCES public.sections(id) ON DELETE CASCADE,
    term_id UUID NOT NULL REFERENCES public.terms(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT teaching_assignment_unique UNIQUE (subject_id, section_id, term_id)
);

CREATE INDEX IF NOT EXISTS idx_teaching_faculty ON public.teaching_assignments(faculty_id);
CREATE INDEX IF NOT EXISTS idx_teaching_section ON public.teaching_assignments(section_id);
CREATE INDEX IF NOT EXISTS idx_teaching_college ON public.teaching_assignments(college_id);

-- 14. STUDENT DOCUMENTS
CREATE TABLE IF NOT EXISTS public.student_documents (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    title TEXT NOT NULL, -- e.g. '10th Marks Card', 'Transfer Certificate'
    document_type TEXT NOT NULL, -- 'id_proof', 'marksheet', 'certificate', 'other'
    storage_path TEXT NOT NULL,
    file_size_bytes BIGINT,
    mime_type TEXT,
    verified BOOLEAN NOT NULL DEFAULT false,
    verified_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_student_docs_student ON public.student_documents(student_id);
CREATE INDEX IF NOT EXISTS idx_student_docs_college ON public.student_documents(college_id);

-- 15. IMPORT JOBS (For Bulk CSV/Excel Processing Audit)
CREATE TABLE IF NOT EXISTS public.import_jobs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    created_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    target_type TEXT NOT NULL CHECK (target_type IN ('students', 'faculty', 'subjects')),
    status TEXT NOT NULL DEFAULT 'processing' CHECK (status IN ('processing', 'completed', 'failed', 'partial')),
    total_rows INT NOT NULL DEFAULT 0,
    success_rows INT NOT NULL DEFAULT 0,
    error_rows INT NOT NULL DEFAULT 0,
    errors_json JSONB DEFAULT '[]'::jsonb,
    storage_path TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_import_jobs_college ON public.import_jobs(college_id, created_at DESC);


-- -----------------------------------------------------------------------------
-- QUOTA & INTEGRITY TRIGGERS
-- -----------------------------------------------------------------------------

-- Trigger function to check student quota before inserting new student
CREATE OR REPLACE FUNCTION private.check_student_quota()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, private
AS $$
DECLARE
    v_max_students INT;
    v_current_count INT;
BEGIN
    SELECT max_students INTO v_max_students
    FROM public.college_settings
    WHERE college_id = NEW.college_id;

    IF v_max_students IS NOT NULL AND v_max_students > 0 THEN
        SELECT count(*) INTO v_current_count
        FROM public.students
        WHERE college_id = NEW.college_id AND is_active = true;

        IF v_current_count >= v_max_students THEN
            RAISE EXCEPTION 'College has reached its student quota limit of %', v_max_students
                USING ERRCODE = 'P0001';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_check_student_quota ON public.students;
CREATE TRIGGER trg_check_student_quota
    BEFORE INSERT ON public.students
    FOR EACH ROW
    EXECUTE FUNCTION private.check_student_quota();

-- Trigger function to check faculty quota before inserting new faculty
CREATE OR REPLACE FUNCTION private.check_faculty_quota()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, private
AS $$
DECLARE
    v_max_faculty INT;
    v_current_count INT;
BEGIN
    SELECT max_faculty INTO v_max_faculty
    FROM public.college_settings
    WHERE college_id = NEW.college_id;

    IF v_max_faculty IS NOT NULL AND v_max_faculty > 0 THEN
        SELECT count(*) INTO v_current_count
        FROM public.faculty
        WHERE college_id = NEW.college_id AND is_active = true;

        IF v_current_count >= v_max_faculty THEN
            RAISE EXCEPTION 'College has reached its faculty quota limit of %', v_max_faculty
                USING ERRCODE = 'P0001';
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_check_faculty_quota ON public.faculty;
CREATE TRIGGER trg_check_faculty_quota
    BEFORE INSERT ON public.faculty
    FOR EACH ROW
    EXECUTE FUNCTION private.check_faculty_quota();


-- -----------------------------------------------------------------------------
-- ROW LEVEL SECURITY (RLS) POLICIES
-- -----------------------------------------------------------------------------

ALTER TABLE public.academic_years ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.terms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.programs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.faculty ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.faculty_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.class_enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.teaching_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.import_jobs ENABLE ROW LEVEL SECURITY;

-- Helper to check if current user is faculty of a college
CREATE OR REPLACE FUNCTION private.current_user_faculty_id()
RETURNS UUID
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
    SELECT id FROM public.faculty WHERE profile_id = auth.uid() LIMIT 1;
$$;

-- Helper to check if current user is student of a college
CREATE OR REPLACE FUNCTION private.current_user_student_id()
RETURNS UUID
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
    SELECT id FROM public.students WHERE profile_id = auth.uid() LIMIT 1;
$$;

-- 1. ACADEMIC YEARS
CREATE POLICY "super_admin_all_academic_years" ON public.academic_years
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_academic_years" ON public.academic_years
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_academic_years" ON public.academic_years
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 2. TERMS
CREATE POLICY "super_admin_all_terms" ON public.terms
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_terms" ON public.terms
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_terms" ON public.terms
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 3. DEPARTMENTS
CREATE POLICY "super_admin_all_departments" ON public.departments
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_departments" ON public.departments
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_departments" ON public.departments
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 4. PROGRAMS
CREATE POLICY "super_admin_all_programs" ON public.programs
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_programs" ON public.programs
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_programs" ON public.programs
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 5. CLASSES
CREATE POLICY "super_admin_all_classes" ON public.classes
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_classes" ON public.classes
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_classes" ON public.classes
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 6. SECTIONS
CREATE POLICY "super_admin_all_sections" ON public.sections
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_sections" ON public.sections
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_sections" ON public.sections
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 7. ROOMS
CREATE POLICY "super_admin_all_rooms" ON public.rooms
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_rooms" ON public.rooms
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_rooms" ON public.rooms
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 8. SUBJECTS
CREATE POLICY "super_admin_all_subjects" ON public.subjects
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_subjects" ON public.subjects
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_subjects" ON public.subjects
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- 9. FACULTY
CREATE POLICY "super_admin_all_faculty" ON public.faculty
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_faculty" ON public.faculty
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_select_self" ON public.faculty
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND profile_id = auth.uid()
    );

CREATE POLICY "members_select_faculty_directory" ON public.faculty
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND is_active = true
    );

-- 10. FACULTY PERMISSIONS
CREATE POLICY "super_admin_all_faculty_permissions" ON public.faculty_permissions
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_faculty_permissions" ON public.faculty_permissions
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_read_own_permissions" ON public.faculty_permissions
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND faculty_id = (SELECT private.current_user_faculty_id())
    );

-- 11. STUDENTS
CREATE POLICY "super_admin_all_students" ON public.students
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_students" ON public.students
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_select_students" ON public.students
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'faculty'
    );

CREATE POLICY "student_select_self" ON public.students
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND profile_id = auth.uid()
    );

-- 12. CLASS ENROLLMENTS
CREATE POLICY "super_admin_all_enrollments" ON public.class_enrollments
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_enrollments" ON public.class_enrollments
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_select_enrollments" ON public.class_enrollments
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'faculty'
    );

CREATE POLICY "student_select_own_enrollments" ON public.class_enrollments
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    );

-- 13. TEACHING ASSIGNMENTS
CREATE POLICY "super_admin_all_assignments" ON public.teaching_assignments
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_assignments" ON public.teaching_assignments
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_select_assignments" ON public.teaching_assignments
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'faculty'
    );

CREATE POLICY "students_select_class_assignments" ON public.teaching_assignments
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND section_id IN (
            SELECT section_id FROM public.class_enrollments
            WHERE student_id = (SELECT private.current_user_student_id())
            AND status = 'active'
        )
    );

-- 14. STUDENT DOCUMENTS
CREATE POLICY "super_admin_all_documents" ON public.student_documents
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_documents" ON public.student_documents
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "student_manage_own_documents" ON public.student_documents
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    );

-- 15. IMPORT JOBS
CREATE POLICY "super_admin_all_import_jobs" ON public.import_jobs
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_manage_import_jobs" ON public.import_jobs
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );
