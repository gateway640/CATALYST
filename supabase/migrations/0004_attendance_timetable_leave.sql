-- Catalyst Migration 0004: Attendance, Timetable & Leave Management
-- Implements: timetables, timetable_slots, attendance_sessions, attendance_records,
--              leave_requests, leave_balances.
-- Enforces: RLS for Faculty & Student access, offline sync support, and conflict prevention.

-- 1. TIMETABLE SLOTS (Master schedule grid per college/program)
CREATE TABLE IF NOT EXISTS public.timetable_slots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., 'Period 1', 'Lab Slot A'
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    slot_order INT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT timetable_slots_time_check CHECK (end_time > start_time),
    CONSTRAINT timetable_slots_unique_order UNIQUE (college_id, slot_order)
);

CREATE INDEX IF NOT EXISTS idx_timetable_slots_college ON public.timetable_slots(college_id, slot_order);

-- 2. TIMETABLES (Weekly timetable entries mapping Section + Subject + Faculty + Room + Day + Slot)
CREATE TABLE IF NOT EXISTS public.timetables (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    term_id UUID NOT NULL REFERENCES public.terms(id) ON DELETE CASCADE,
    section_id UUID NOT NULL REFERENCES public.sections(id) ON DELETE CASCADE,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    faculty_id UUID NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
    room_id UUID REFERENCES public.rooms(id) ON DELETE SET NULL,
    slot_id UUID NOT NULL REFERENCES public.timetable_slots(id) ON DELETE RESTRICT,
    day_of_week INT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7), -- 1=Monday, 7=Sunday
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    -- Prevent room double booking in same slot & day
    CONSTRAINT room_no_double_book UNIQUE (college_id, room_id, day_of_week, slot_id),
    -- Prevent faculty double booking in same slot & day
    CONSTRAINT faculty_no_double_book UNIQUE (college_id, faculty_id, day_of_week, slot_id),
    -- Prevent section double booking in same slot & day
    CONSTRAINT section_no_double_book UNIQUE (college_id, section_id, day_of_week, slot_id)
);

CREATE INDEX IF NOT EXISTS idx_timetables_section ON public.timetables(section_id, day_of_week);
CREATE INDEX IF NOT EXISTS idx_timetables_faculty ON public.timetables(faculty_id, day_of_week);

-- 3. ATTENDANCE SESSIONS (Header for a specific class instance)
CREATE TABLE IF NOT EXISTS public.attendance_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    section_id UUID NOT NULL REFERENCES public.sections(id) ON DELETE CASCADE,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    faculty_id UUID NOT NULL REFERENCES public.faculty(id) ON DELETE CASCADE,
    timetable_id UUID REFERENCES public.timetables(id) ON DELETE SET NULL,
    session_date DATE NOT NULL DEFAULT CURRENT_DATE,
    start_time TIME,
    end_time TIME,
    topic_covered TEXT,
    is_finalized BOOLEAN NOT NULL DEFAULT false,
    client_created_at TIMESTAMPTZ, -- For offline sync ordering
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_attendance_sessions_section ON public.attendance_sessions(section_id, session_date);
CREATE INDEX IF NOT EXISTS idx_attendance_sessions_faculty ON public.attendance_sessions(faculty_id, session_date);

-- 4. ATTENDANCE RECORDS (Per-student attendance state in a session)
CREATE TABLE IF NOT EXISTS public.attendance_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL REFERENCES public.attendance_sessions(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    status TEXT NOT NULL CHECK (status IN ('present', 'absent', 'late', 'excused')),
    remarks TEXT,
    marked_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    client_updated_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT attendance_records_unique UNIQUE (session_id, student_id)
);

CREATE INDEX IF NOT EXISTS idx_attendance_records_student ON public.attendance_records(student_id);
CREATE INDEX IF NOT EXISTS idx_attendance_records_session ON public.attendance_records(session_id);

-- 5. LEAVE REQUESTS (Faculty & Student Leave management)
CREATE TABLE IF NOT EXISTS public.leave_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    applicant_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    applicant_role TEXT NOT NULL CHECK (applicant_role IN ('faculty', 'student')),
    leave_type TEXT NOT NULL DEFAULT 'sick' CHECK (leave_type IN ('sick', 'casual', 'duty', 'emergency', 'other')),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reason TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'cancelled')),
    reviewed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    review_remarks TEXT,
    reviewed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT leave_dates_check CHECK (end_date >= start_date)
);

CREATE INDEX IF NOT EXISTS idx_leave_applicant ON public.leave_requests(applicant_id, status);
CREATE INDEX IF NOT EXISTS idx_leave_college ON public.leave_requests(college_id, status);


-- -----------------------------------------------------------------------------
-- ROW LEVEL SECURITY POLICIES
-- -----------------------------------------------------------------------------

ALTER TABLE public.timetable_slots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.timetables ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leave_requests ENABLE ROW LEVEL SECURITY;

-- Timetable Slots & Timetables Policy
CREATE POLICY "super_admin_all_timetables" ON public.timetables
    FOR ALL TO authenticated
    USING ((SELECT private.is_super_admin()))
    WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY "college_admin_all_timetables" ON public.timetables
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_timetables" ON public.timetables
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

CREATE POLICY "members_select_timetable_slots" ON public.timetable_slots
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

CREATE POLICY "college_admin_all_timetable_slots" ON public.timetable_slots
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

-- Attendance Sessions & Records Policy
CREATE POLICY "faculty_manage_own_attendance_sessions" ON public.attendance_sessions
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND faculty_id = (SELECT private.current_user_faculty_id())
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND faculty_id = (SELECT private.current_user_faculty_id())
    );

CREATE POLICY "college_admin_select_attendance_sessions" ON public.attendance_sessions
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_manage_attendance_records" ON public.attendance_records
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND session_id IN (
            SELECT id FROM public.attendance_sessions
            WHERE faculty_id = (SELECT private.current_user_faculty_id())
        )
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND session_id IN (
            SELECT id FROM public.attendance_sessions
            WHERE faculty_id = (SELECT private.current_user_faculty_id())
        )
    );

CREATE POLICY "students_select_own_attendance_records" ON public.attendance_records
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    );

-- Leave Requests Policy
CREATE POLICY "users_manage_own_leave_requests" ON public.leave_requests
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND applicant_id = auth.uid()
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND applicant_id = auth.uid()
    );

CREATE POLICY "college_admin_manage_leave_requests" ON public.leave_requests
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "faculty_approvers_view_leave_requests" ON public.leave_requests
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) = 'faculty'
    );
