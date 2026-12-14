-- Catalyst Migration 0013: Single Fixed College -> Multi-School Hierarchy Core Schema
-- Preserves live data (GODAVARI GLOBAL UNIVERSITY -> institution singleton + initial School 'scse').
-- Transitions college_id -> school_id, college_admin -> school_admin, removes SaaS plans/billing/codes.

-- =============================================================================
-- 1. UNSCHEDULE BILLING EXPIRY CRON & DROP OLD POLICIES / HELPERS SAFELY
-- =============================================================================
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'cron') THEN
    PERFORM cron.unschedule(jobid)
    FROM cron.job
    WHERE jobname = 'catalyst_daily_expiry';
  END IF;
EXCEPTION WHEN OTHERS THEN
  NULL;
END $$;

DROP FUNCTION IF EXISTS public.run_daily_expiry_check();
DROP FUNCTION IF EXISTS public.set_maintenance(text, uuid, boolean, text, timestamptz);
DROP FUNCTION IF EXISTS public.list_public_admission_programs(text);
DROP FUNCTION IF EXISTS public.submit_public_admission(text, uuid, text, text, text, date, text, text, text, numeric);
DROP FUNCTION IF EXISTS public.check_admission_status_public(text, text, text);
DROP FUNCTION IF EXISTS public.broadcast_platform_announcement(text, text, uuid);

DO $$
DECLARE
  pol record;
BEGIN
  FOR pol IN
    SELECT schemaname, tablename, policyname
    FROM pg_policies
    WHERE schemaname = 'public'
       OR (schemaname = 'storage' AND tablename = 'objects' AND (
            policyname LIKE 'catalyst_%' OR policyname LIKE 'college_%'
          ))
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS %I ON %I.%I;', pol.policyname, pol.schemaname, pol.tablename);
  END LOOP;
END $$;

DROP TRIGGER IF EXISTS trg_audit_colleges ON public.colleges;
DROP TRIGGER IF EXISTS trg_colleges_updated_at ON public.colleges;
DROP TRIGGER IF EXISTS trg_audit_college_settings ON public.college_settings;
DROP TRIGGER IF EXISTS trg_college_settings_updated_at ON public.college_settings;
DROP TRIGGER IF EXISTS trg_audit_platform_settings ON public.platform_settings;
DROP TRIGGER IF EXISTS trg_platform_settings_updated_at ON public.platform_settings;

DROP FUNCTION IF EXISTS private.is_blocked_by_maintenance(uuid);
DROP FUNCTION IF EXISTS private.is_college_admin(uuid);
DROP FUNCTION IF EXISTS private.current_user_college_id();

-- =============================================================================
-- 2. CREATE SINGLETON INSTITUTION TABLES & MIGRATE COLLEGE DATA
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.institution (
  id integer PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  name text NOT NULL CHECK (char_length(trim(name)) >= 2),
  short_code text NOT NULL DEFAULT 'CAT' CHECK (short_code ~ '^[A-Za-z0-9]{2,12}$'),
  logo_path text,
  address text,
  contact_email text,
  contact_phone text,
  website text,
  timezone text NOT NULL DEFAULT 'Asia/Kolkata',
  branding_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  pin_length integer NOT NULL DEFAULT 10 CHECK (pin_length BETWEEN 4 AND 16),
  pin_format_hint text,
  bootstrapped_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.institution_settings (
  id integer PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  maintenance_enabled boolean NOT NULL DEFAULT false,
  maintenance_message text NOT NULL DEFAULT 'Institution portal is undergoing scheduled maintenance. Please check back shortly.',
  maintenance_ends_at timestamptz,
  min_app_version text NOT NULL DEFAULT '1.0.0',
  platform_announcement text,
  attendance_threshold_pct numeric(5,2) NOT NULL DEFAULT 75.00 CHECK (attendance_threshold_pct BETWEEN 0 AND 100),
  attendance_edit_window_hours integer NOT NULL DEFAULT 24 CHECK (attendance_edit_window_hours >= 0),
  allow_school_policy_overrides boolean NOT NULL DEFAULT false,
  require_super_admin_result_approval boolean NOT NULL DEFAULT false,
  cross_school_approval_mode text NOT NULL DEFAULT 'either_or_super'
    CHECK (cross_school_approval_mode IN ('super_admin_only', 'both_school_admins', 'either_or_super')),
  updated_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.institution (
  id, name, short_code, logo_path, address, contact_email, contact_phone,
  timezone, branding_json, pin_length, bootstrapped_at, created_at, updated_at
)
SELECT
  1,
  COALESCE(c.name, 'Catalyst University'),
  CASE
    WHEN c.code IS NOT NULL AND length(c.code) >= 2 THEN upper(left(regexp_replace(c.code, '[^a-zA-Z0-9]', '', 'g'), 10))
    ELSE 'CAT'
  END,
  c.logo_path,
  c.address,
  c.contact_email,
  c.contact_phone,
  COALESCE(c.timezone, 'Asia/Kolkata'),
  COALESCE(c.branding_json, '{}'::jsonb),
  COALESCE(c.pin_length, 10),
  COALESCE(c.created_at, now()),
  COALESCE(c.created_at, now()),
  now()
FROM public.colleges c
WHERE c.deleted_at IS NULL
ORDER BY c.created_at ASC
LIMIT 1
ON CONFLICT (id) DO NOTHING;

-- Update short_code cleanly for GGU when present
UPDATE public.institution
SET short_code = 'GGU'
WHERE upper(name) LIKE '%GODAVARI GLOBAL UNIVERSITY%'
  AND short_code = 'GGURPU';

INSERT INTO public.institution (id, name, short_code, bootstrapped_at)
VALUES (1, 'Catalyst Institute', 'CAT', CASE WHEN EXISTS (SELECT 1 FROM public.profiles WHERE role = 'super_admin' AND deleted_at IS NULL) THEN now() ELSE NULL END)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.institution_settings (
  id, maintenance_enabled, maintenance_message, maintenance_ends_at,
  min_app_version, platform_announcement, attendance_threshold_pct,
  attendance_edit_window_hours, updated_by, updated_at
)
SELECT
  1,
  COALESCE(ps.maintenance_enabled, false),
  COALESCE(ps.maintenance_message, 'Institution portal is undergoing scheduled maintenance. Please check back shortly.'),
  ps.maintenance_ends_at,
  COALESCE(ps.min_app_version, '1.0.0'),
  ps.platform_announcement,
  COALESCE(c.attendance_threshold_pct, 75.00),
  COALESCE(c.attendance_edit_window_hours, 24),
  ps.updated_by,
  now()
FROM public.platform_settings ps
LEFT JOIN public.colleges c ON c.deleted_at IS NULL
WHERE ps.id = 1
ORDER BY c.created_at ASC
LIMIT 1
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.institution_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING;

-- =============================================================================
-- 3. TRANSFORM COLLEGES + COLLEGE_SETTINGS -> SCHOOLS (PRESERVING UUIDs)
-- =============================================================================
ALTER TABLE public.colleges DROP CONSTRAINT IF EXISTS colleges_code_check;
ALTER TABLE public.colleges DROP CONSTRAINT IF EXISTS colleges_code_key;
DROP INDEX IF EXISTS public.colleges_code_key;
DROP INDEX IF EXISTS public.idx_colleges_active;

ALTER TABLE public.colleges RENAME TO schools;

ALTER TABLE public.schools
  ADD COLUMN IF NOT EXISTS description text,
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'active',
  ADD COLUMN IF NOT EXISTS omr_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS ai_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS quizzes_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS fees_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS certificates_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS admissions_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS hostel_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS transport_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS library_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS placements_enabled boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS allow_policy_overrides boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS max_students integer,
  ADD COLUMN IF NOT EXISTS max_faculty integer,
  ADD COLUMN IF NOT EXISTS storage_quota_mb integer NOT NULL DEFAULT 4096,
  ADD COLUMN IF NOT EXISTS maintenance_enabled boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS maintenance_message text DEFAULT 'This school portal is temporarily under maintenance.',
  ADD COLUMN IF NOT EXISTS maintenance_ends_at timestamptz,
  ADD COLUMN IF NOT EXISTS working_days integer[] NOT NULL DEFAULT ARRAY[1,2,3,4,5,6],
  ADD COLUMN IF NOT EXISTS period_count integer NOT NULL DEFAULT 7,
  ADD COLUMN IF NOT EXISTS period_timings_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  ADD COLUMN IF NOT EXISTS omr_auto_validate boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS leave_approval_levels integer NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS session_timeout_minutes integer NOT NULL DEFAULT 60;

UPDATE public.schools s
SET
  status = CASE WHEN cs.status = 'suspended' THEN 'suspended' ELSE 'active' END,
  omr_enabled = COALESCE(cs.omr_enabled, true),
  ai_enabled = COALESCE(cs.ai_enabled, true),
  quizzes_enabled = COALESCE(cs.quizzes_enabled, true),
  fees_enabled = COALESCE(cs.fees_enabled, true),
  certificates_enabled = COALESCE(cs.certificates_enabled, true),
  admissions_enabled = COALESCE(cs.admissions_enabled, true),
  hostel_enabled = COALESCE(cs.hostel_enabled, true),
  transport_enabled = COALESCE(cs.transport_enabled, true),
  library_enabled = COALESCE(cs.library_enabled, true),
  placements_enabled = COALESCE(cs.placements_enabled, true),
  max_students = cs.max_students,
  max_faculty = cs.max_faculty,
  storage_quota_mb = COALESCE(cs.storage_quota_mb, 4096),
  maintenance_enabled = COALESCE(cs.maintenance_enabled, false),
  maintenance_message = COALESCE(cs.maintenance_message, s.maintenance_message),
  maintenance_ends_at = cs.maintenance_ends_at,
  working_days = COALESCE(cs.working_days, s.working_days),
  period_count = COALESCE(cs.period_count, s.period_count),
  period_timings_json = COALESCE(cs.period_timings_json, s.period_timings_json),
  omr_auto_validate = COALESCE(cs.omr_auto_validate, false),
  leave_approval_levels = COALESCE(cs.leave_approval_levels, 1),
  session_timeout_minutes = COALESCE(cs.session_timeout_minutes, 60)
FROM public.college_settings cs
WHERE cs.college_id = s.id;

-- Convert the preserved live campus row ('ggurpu') cleanly into the initial School inside the college
UPDATE public.schools
SET
  name = 'School of Computing & Engineering',
  code = 'scse',
  description = 'Primary academic school migrated from GODAVARI GLOBAL UNIVERSITY'
WHERE code = 'ggurpu' OR upper(name) = 'GODAVARI GLOBAL UNIVERSITY';

ALTER TABLE public.schools DROP CONSTRAINT IF EXISTS schools_status_check;
ALTER TABLE public.schools ADD CONSTRAINT schools_status_check CHECK (status IN ('active', 'suspended'));
ALTER TABLE public.schools DROP CONSTRAINT IF EXISTS schools_code_check;
ALTER TABLE public.schools ADD CONSTRAINT schools_code_check CHECK (code ~ '^[a-z0-9]{2,16}$');
ALTER TABLE public.schools DROP CONSTRAINT IF EXISTS schools_code_key;
ALTER TABLE public.schools ADD CONSTRAINT schools_code_key UNIQUE (code);
CREATE INDEX IF NOT EXISTS idx_schools_active ON public.schools (status, deleted_at, code);

DROP TABLE IF EXISTS public.college_settings;
DROP TABLE IF EXISTS public.platform_settings;

-- =============================================================================
-- 4. UPDATE PROFILES, AUTH METADATA, AND RENAME college_id -> school_id EVERYWHERE
-- =============================================================================
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS chk_profile_college_role;
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_role_check;

ALTER TABLE public.profiles DISABLE TRIGGER trg_profiles_anti_escalation;
ALTER TABLE public.profiles DISABLE TRIGGER trg_audit_profiles;
UPDATE public.profiles SET role = 'school_admin' WHERE role = 'college_admin';
ALTER TABLE public.profiles ENABLE TRIGGER trg_audit_profiles;
ALTER TABLE public.profiles ENABLE TRIGGER trg_profiles_anti_escalation;

UPDATE auth.users u
SET raw_app_meta_data =
  (COALESCE(u.raw_app_meta_data, '{}'::jsonb) - 'college_id')
  || jsonb_build_object(
       'role', CASE WHEN u.raw_app_meta_data->>'role' = 'college_admin' THEN 'school_admin' ELSE COALESCE(u.raw_app_meta_data->>'role', 'student') END,
       'school_id', u.raw_app_meta_data->'college_id'
     )
WHERE u.raw_app_meta_data ? 'college_id'
   OR u.raw_app_meta_data->>'role' = 'college_admin';

-- Rename college_id -> school_id on EVERY public table carrying it
DO $$
DECLARE
  r record;
BEGIN
  FOR r IN
    SELECT table_name
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND column_name = 'college_id'
    ORDER BY table_name
  LOOP
    EXECUTE format('ALTER TABLE public.%I RENAME COLUMN college_id TO school_id;', r.table_name);
  END LOOP;
END $$;

ALTER TABLE public.profiles ADD CONSTRAINT profiles_role_check
  CHECK (role IN ('super_admin', 'school_admin', 'faculty', 'student'));
ALTER TABLE public.profiles ADD CONSTRAINT chk_profile_school_role
  CHECK ((role = 'super_admin' AND school_id IS NULL) OR (role <> 'super_admin' AND school_id IS NOT NULL));

-- Temporarily suppress audit trigger while migrating admins designation
ALTER TABLE public.admins DISABLE TRIGGER trg_audit_admins;
UPDATE public.admins
SET designation = 'School Administrator'
WHERE designation = 'College Administrator';
ALTER TABLE public.admins ENABLE TRIGGER trg_audit_admins;
ALTER TABLE public.admins ALTER COLUMN designation SET DEFAULT 'School Administrator';

-- =============================================================================
-- 5. COLLEGE-WIDE UNIQUENESS, SHARED NULLABLE POLICIES & CROSS-SCHOOL SUPPORT
-- =============================================================================
-- Students: PIN is unique across the ENTIRE fixed college (no college code)
ALTER TABLE public.students DROP CONSTRAINT IF EXISTS students_unique_pin;
DROP INDEX IF EXISTS public.students_unique_pin;
ALTER TABLE public.students ADD CONSTRAINT students_pin_number_key UNIQUE (pin_number);
ALTER TABLE public.students
  ADD COLUMN IF NOT EXISTS status text NOT NULL DEFAULT 'active';
ALTER TABLE public.students DROP CONSTRAINT IF EXISTS students_status_check;
ALTER TABLE public.students ADD CONSTRAINT students_status_check
  CHECK (status IN ('active', 'graduated', 'transferred', 'dropped', 'suspended'));

-- Faculty: employee_id unique across the entire college
ALTER TABLE public.faculty DROP CONSTRAINT IF EXISTS faculty_unique_emp;
DROP INDEX IF EXISTS public.faculty_unique_emp;
ALTER TABLE public.faculty ADD CONSTRAINT faculty_employee_id_key UNIQUE (employee_id);

-- Faculty permissions: explicit HOD & Exam Controller toggles
ALTER TABLE public.faculty_permissions
  ADD COLUMN IF NOT EXISTS is_hod boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS is_exam_controller boolean NOT NULL DEFAULT false;

-- Timetables: faculty cannot be double-booked across DIFFERENT schools in the same slot
ALTER TABLE public.timetables DROP CONSTRAINT IF EXISTS faculty_no_double_book;
DROP INDEX IF EXISTS public.faculty_no_double_book;
CREATE UNIQUE INDEX faculty_no_double_book
  ON public.timetables (faculty_id, day_of_week, slot_id)
  WHERE is_active = true;

-- Shared policy tables: school_id IS NULL = college-wide policy owned by Super Admin
ALTER TABLE public.academic_years ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.terms ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.holidays ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.grading_schemes ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.certificate_templates ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.omr_templates ALTER COLUMN school_id DROP NOT NULL;

-- Hybrid campus facility tables: school_id IS NULL = shared institution catalog
ALTER TABLE public.hostels ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.transport_routes ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.library_books ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.campus_clubs ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.placement_drives ALTER COLUMN school_id DROP NOT NULL;
ALTER TABLE public.scholarships ALTER COLUMN school_id DROP NOT NULL;

-- Promote existing academic years, terms, holidays, grading schemes to college-wide defaults
UPDATE public.academic_years SET school_id = NULL;
UPDATE public.terms SET school_id = NULL;
UPDATE public.holidays SET school_id = NULL;
UPDATE public.grading_schemes SET school_id = NULL;

-- Replace unique constraints with NULLS NOT DISTINCT so school_id IS NULL defaults remain unique
ALTER TABLE public.academic_years DROP CONSTRAINT IF EXISTS academic_years_unique_name;
CREATE UNIQUE INDEX IF NOT EXISTS idx_academic_years_school_name_uq
  ON public.academic_years (school_id, name) NULLS NOT DISTINCT;

ALTER TABLE public.grading_schemes DROP CONSTRAINT IF EXISTS grading_schemes_unique_name;
CREATE UNIQUE INDEX IF NOT EXISTS idx_grading_schemes_school_name_uq
  ON public.grading_schemes (school_id, name) NULLS NOT DISTINCT;

ALTER TABLE public.certificate_templates DROP CONSTRAINT IF EXISTS certificate_templates_unique;
CREATE UNIQUE INDEX IF NOT EXISTS idx_certificate_templates_school_name_uq
  ON public.certificate_templates (school_id, name) NULLS NOT DISTINCT;

ALTER TABLE public.holidays DROP CONSTRAINT IF EXISTS holidays_college_id_holiday_date_key;
ALTER TABLE public.holidays DROP CONSTRAINT IF EXISTS holidays_school_id_holiday_date_key;
CREATE UNIQUE INDEX IF NOT EXISTS idx_holidays_school_date_uq
  ON public.holidays (school_id, holiday_date) NULLS NOT DISTINCT;

ALTER TABLE public.hostels DROP CONSTRAINT IF EXISTS hostels_college_id_code_key;
CREATE UNIQUE INDEX IF NOT EXISTS idx_hostels_school_code_uq
  ON public.hostels (school_id, code) NULLS NOT DISTINCT;

ALTER TABLE public.transport_routes DROP CONSTRAINT IF EXISTS transport_routes_college_id_route_code_key;
CREATE UNIQUE INDEX IF NOT EXISTS idx_transport_routes_school_code_uq
  ON public.transport_routes (school_id, route_code) NULLS NOT DISTINCT;

-- Exam result approval gate support
ALTER TABLE public.exams
  ADD COLUMN IF NOT EXISTS super_admin_approved_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS super_admin_approved_at timestamptz;
ALTER TABLE public.exams DROP CONSTRAINT IF EXISTS exams_status_check;
ALTER TABLE public.exams ADD CONSTRAINT exams_status_check
  CHECK (status IN ('draft','scheduled','ongoing','marking','validation','pending_super_admin','published','closed'));

-- =============================================================================
-- 6. CROSS-SCHOOL REQUESTS TABLE & LINKED FLAGS
-- =============================================================================
CREATE TABLE IF NOT EXISTS public.cross_school_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  request_type text NOT NULL CHECK (request_type IN ('student_transfer', 'visiting_faculty', 'open_elective')),
  source_school_id uuid NOT NULL REFERENCES public.schools(id) ON DELETE CASCADE,
  target_school_id uuid NOT NULL REFERENCES public.schools(id) ON DELETE CASCADE,
  student_id uuid REFERENCES public.students(id) ON DELETE CASCADE,
  faculty_id uuid REFERENCES public.faculty(id) ON DELETE CASCADE,
  target_subject_id uuid REFERENCES public.subjects(id) ON DELETE CASCADE,
  target_section_id uuid REFERENCES public.sections(id) ON DELETE CASCADE,
  term_id uuid REFERENCES public.terms(id) ON DELETE SET NULL,
  reason text NOT NULL CHECK (char_length(trim(reason)) >= 3),
  status text NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'source_approved', 'target_approved', 'approved', 'rejected', 'cancelled')),
  source_approved_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  source_approved_at timestamptz,
  target_approved_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  target_approved_at timestamptz,
  super_admin_decided_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  super_admin_decided_at timestamptz,
  decision_note text,
  requested_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  executed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CHECK (source_school_id <> target_school_id)
);

CREATE INDEX IF NOT EXISTS idx_cross_school_req_status ON public.cross_school_requests (status, request_type, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_cross_school_req_schools ON public.cross_school_requests (source_school_id, target_school_id);
CREATE INDEX IF NOT EXISTS idx_cross_school_req_student ON public.cross_school_requests (student_id) WHERE student_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_cross_school_req_faculty ON public.cross_school_requests (faculty_id) WHERE faculty_id IS NOT NULL;

ALTER TABLE public.teaching_assignments
  ADD COLUMN IF NOT EXISTS is_cross_school boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS cross_school_request_id uuid REFERENCES public.cross_school_requests(id) ON DELETE SET NULL;

ALTER TABLE public.course_registrations
  ADD COLUMN IF NOT EXISTS is_cross_school boolean NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS cross_school_request_id uuid REFERENCES public.cross_school_requests(id) ON DELETE SET NULL;

-- Recreate updated_at & audit triggers on institution / institution_settings / schools / cross_school_requests
CREATE TRIGGER trg_institution_updated_at
  BEFORE UPDATE ON public.institution
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_institution_settings_updated_at
  BEFORE UPDATE ON public.institution_settings
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_schools_updated_at
  BEFORE UPDATE ON public.schools
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_cross_school_requests_updated_at
  BEFORE UPDATE ON public.cross_school_requests
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- Enable RLS on all newly created tables immediately
ALTER TABLE public.institution ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.institution FORCE ROW LEVEL SECURITY;
ALTER TABLE public.institution_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.institution_settings FORCE ROW LEVEL SECURITY;
ALTER TABLE public.cross_school_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cross_school_requests FORCE ROW LEVEL SECURITY;
