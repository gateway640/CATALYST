# Catalyst: Database Schema & Data Model (Single-College, Multi-School)

All relational tables live in `public` on **PostgreSQL 17** (Supabase project `lccntisrpkyeeheduepi`). Schema evolution runs strictly through sequential, versioned SQL migrations in `supabase/migrations/`.

---

## 1. Design Conventions

1. **Single Fixed College (`institution`) + School Partitioning (`school_id`):**
   - `public.institution` (`id = 1`) and `public.institution_settings` (`id = 1`) represent the single college.
   - All SaaS multi-college concepts (`colleges` creation, `college_code`, `plan`, `trial_ends_at`, `subscription_ends_at`, `expired` billing status) are removed.
   - School-owned tables carry `school_id uuid NOT NULL REFERENCES public.schools(id) ON DELETE RESTRICT` with leading composite indexes `(school_id, ...)`.
   - Shared college-policy tables (`academic_years`, `terms`, `holidays`, `grading_schemes`, `certificate_templates`, `omr_templates`) make `school_id` **nullable**: `NULL` = college-wide shared policy owned by Super Admin; non-null = per-school override (permitted only when overrides are enabled).
2. **Primary Keys & Timestamps:** `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`, `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()` via `private.set_updated_at()`, and `deleted_at timestamptz` for recoverable entities.
3. **Data Types & Constraints:** Money stored in integer minor units (paise) or explicit numeric amounts; strict `CHECK` constraints for enums/ranges; `students.pin_number` unique across the **entire college** (`UNIQUE(pin_number)`).
4. **Composite Integrity & Audit:** Foreign keys keep parent-child records inside consistent school boundaries; sensitive tables emit append-only entries into `public.audit_logs`.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    INSTITUTION ||--|| INSTITUTION_SETTINGS : "configured_by"
    INSTITUTION ||--o{ SCHOOLS : "contains"
    INSTITUTION ||--o{ PROFILES : "hosts"

    SCHOOLS ||--o{ PROFILES : "scopes_staff_students"
    PROFILES ||--o| ADMINS : "role=school_admin"
    PROFILES ||--o| FACULTY : "role=faculty"
    PROFILES ||--o| STUDENTS : "role=student"

    SCHOOLS ||--o{ DEPARTMENTS : "organizes"
    DEPARTMENTS ||--o{ PROGRAMS : "offers"
    PROGRAMS ||--o{ CLASSES : "defines"
    CLASSES ||--o{ SECTIONS : "splits_into"
    DEPARTMENTS ||--o{ SUBJECTS : "owns"

    ACADEMIC_YEARS ||--o{ TERMS : "contains"
    ACADEMIC_YEARS ||--o{ CLASSES : "anchors"

    FACULTY ||--o{ TEACHING_ASSIGNMENTS : "teaches"
    SUBJECTS ||--o{ TEACHING_ASSIGNMENTS : "assigned"
    SECTIONS ||--o{ TEACHING_ASSIGNMENTS : "for_section"
    TERMS ||--o{ TEACHING_ASSIGNMENTS : "during"

    STUDENTS ||--o{ CLASS_ENROLLMENTS : "enrolled_in"
    SECTIONS ||--o{ CLASS_ENROLLMENTS : "contains"

    SCHOOLS ||--o{ CROSS_SCHOOL_REQUESTS : "source_or_target"
    PROFILES ||--o{ CROSS_SCHOOL_REQUESTS : "subject_user"

    SECTIONS ||--o{ ATTENDANCE_SESSIONS : "tracks"
    ATTENDANCE_SESSIONS ||--o{ ATTENDANCE_RECORDS : "records"
    STUDENTS ||--o{ ATTENDANCE_RECORDS : "marked"

    EXAMS ||--o{ EXAM_SUBJECTS : "papers"
    EXAM_SUBJECTS ||--o{ EXAM_MARKS : "scores"
    EXAM_SUBJECTS ||--o| OMR_EXAMS : "optional_omr"
    OMR_EXAMS ||--o{ OMR_SCANS : "evaluates"
```

---

## 3. Core Tables Catalog

### 3.1 Institution, Schools, Identity & Cross-School Coordination

| Table | Key Columns & Constraints | Indexes |
| :--- | :--- | :--- |
| `institution` | `id int PK DEFAULT 1 CHECK (id = 1)`, `name text NOT NULL`, `short_code text NOT NULL` (display label e.g. `GGU`), `logo_path text`, `address text`, `contact_email text`, `contact_phone text`, `website text`, `timezone text DEFAULT 'Asia/Kolkata'`, `branding_json jsonb`, `pin_length int DEFAULT 10`, `pin_format_hint text`, `bootstrapped_at timestamptz`, `updated_at timestamptz` | Singleton (`id = 1`) |
| `institution_settings` | `id int PK DEFAULT 1 CHECK (id = 1)`, `maintenance_enabled bool DEFAULT false`, `maintenance_message text`, `maintenance_ends_at timestamptz`, `min_app_version text DEFAULT '1.0.0'`, `platform_announcement text`, `attendance_threshold_pct numeric(5,2) DEFAULT 75.00`, `attendance_edit_window_hours int DEFAULT 24`, `allow_school_policy_overrides bool DEFAULT false`, `require_super_admin_result_approval bool DEFAULT false`, `cross_school_approval_mode text DEFAULT 'either_or_super' CHECK (cross_school_approval_mode IN ('super_admin_only','both_school_admins','either_or_super'))`, `updated_by uuid FK(auth.users)` | Singleton (`id = 1`) |
| `schools` | `id uuid PK`, `name text NOT NULL`, `code text UNIQUE NOT NULL` (2-16 lowercase alphanumeric, e.g. `scse`, `seee`), `description text`, `logo_path text`, `contact_email text`, `contact_phone text`, `status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','suspended'))`, `maintenance_enabled bool DEFAULT false`, `maintenance_message text`, `maintenance_ends_at timestamptz`, `omr_enabled bool DEFAULT true`, `ai_enabled bool DEFAULT true`, `quizzes_enabled bool DEFAULT true`, `fees_enabled bool DEFAULT true`, `certificates_enabled bool DEFAULT true`, `admissions_enabled bool DEFAULT true`, `hostel_enabled bool DEFAULT true`, `transport_enabled bool DEFAULT true`, `library_enabled bool DEFAULT true`, `placements_enabled bool DEFAULT true`, `allow_policy_overrides bool DEFAULT false`, `max_students integer CHECK (max_students IS NULL OR max_students > 0)`, `max_faculty integer CHECK (max_faculty IS NULL OR max_faculty > 0)`, `storage_quota_mb int DEFAULT 4096`, `attendance_threshold_pct numeric(5,2)`, `attendance_edit_window_hours int`, `working_days int[] DEFAULT '{1,2,3,4,5,6}'`, `period_count int DEFAULT 7`, `period_timings_json jsonb DEFAULT '[]'`, `omr_auto_validate bool DEFAULT false`, `leave_approval_levels int DEFAULT 1`, `session_timeout_minutes int DEFAULT 60`, `setup_step int DEFAULT 0`, `setup_completed_at timestamptz`, `deleted_at timestamptz` | `UNIQUE(code)`, `idx_schools_status (status, deleted_at)` |
| `profiles` | `id uuid PK FK(auth.users) ON DELETE CASCADE`, `role text NOT NULL CHECK (role IN ('super_admin','school_admin','faculty','student'))`, `school_id uuid FK(schools)` (`CHECK ((role = 'super_admin' AND school_id IS NULL) OR (role <> 'super_admin' AND school_id IS NOT NULL))`), `full_name text NOT NULL`, `email text`, `phone text`, `avatar_path text`, `status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','suspended','invited'))`, `must_change_password bool DEFAULT true`, `last_login_at timestamptz`, `consent_accepted_at timestamptz`, `deleted_at timestamptz` | `idx_profiles_school_role (school_id, role)`, `idx_profiles_email (email)` |
| `admins` | `id uuid PK FK(profiles)`, `school_id uuid NOT NULL FK(schools)`, `designation text DEFAULT 'School Administrator'`, `is_primary bool DEFAULT false` | `idx_admins_school (school_id)` |
| `faculty` | `id uuid PK`, `profile_id uuid UNIQUE NOT NULL FK(profiles)`, `school_id uuid NOT NULL FK(schools)`, `department_id uuid FK(departments)`, `employee_id text NOT NULL`, `designation text`, `qualification text`, `specialization text`, `is_active bool DEFAULT true` | `UNIQUE(employee_id)`, `idx_faculty_school_dept (school_id, department_id)` |
| `faculty_permissions` | `id uuid PK`, `faculty_id uuid UNIQUE NOT NULL FK(faculty)`, `school_id uuid NOT NULL FK(schools)`, `can_manage_timetables bool DEFAULT false`, `can_manage_attendance_exceptions bool DEFAULT false`, `can_manage_exams bool DEFAULT false`, `can_publish_results bool DEFAULT false`, `can_approve_leave bool DEFAULT false`, `is_hod bool DEFAULT false`, `is_exam_controller bool DEFAULT false` | `idx_fac_perms_school (school_id, faculty_id)` |
| `students` | `id uuid PK`, `profile_id uuid UNIQUE NOT NULL FK(profiles)`, `school_id uuid NOT NULL FK(schools)`, `pin_number text UNIQUE NOT NULL`, `admission_number text`, `date_of_birth date`, `gender text`, `blood_group text`, `parent_name text`, `parent_phone text`, `parent_email text`, `is_active bool DEFAULT true`, `status text DEFAULT 'active' CHECK (status IN ('active','graduated','transferred','dropped','suspended'))` | `UNIQUE(pin_number)` (college-wide), `idx_students_school (school_id, is_active)` |
| `cross_school_requests` | `id uuid PK`, `request_type text NOT NULL CHECK (request_type IN ('student_transfer','visiting_faculty','open_elective'))`, `source_school_id uuid NOT NULL FK(schools)`, `target_school_id uuid NOT NULL FK(schools)` (`CHECK (source_school_id <> target_school_id)`), `student_id uuid FK(students)`, `faculty_id uuid FK(faculty)`, `target_subject_id uuid FK(subjects)`, `target_section_id uuid FK(sections)`, `term_id uuid FK(terms)`, `reason text NOT NULL`, `status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','source_approved','target_approved','approved','rejected','cancelled'))`, `source_approved_by uuid FK(profiles)`, `source_approved_at timestamptz`, `target_approved_by uuid FK(profiles)`, `target_approved_at timestamptz`, `super_admin_decided_by uuid FK(profiles)`, `super_admin_decided_at timestamptz`, `decision_note text`, `requested_by uuid NOT NULL FK(profiles)`, `executed_at timestamptz` | `idx_csr_status (status, request_type)`, `idx_csr_schools (source_school_id, target_school_id)` |
| `auth_attempts` | `id uuid PK`, `identifier text NOT NULL`, `ip_address text DEFAULT 'unknown'`, `failed_count int DEFAULT 0`, `locked_until timestamptz`, `last_attempt_at timestamptz` | `UNIQUE(identifier, ip_address)` |
| `impersonation_sessions` | `id uuid PK`, `actor_id uuid NOT NULL FK(profiles)`, `school_id uuid NOT NULL FK(schools)`, `reason text NOT NULL`, `read_only bool DEFAULT true`, `expires_at timestamptz NOT NULL`, `ended_at timestamptz` | `idx_imp_actor (actor_id, school_id)` |
| `audit_logs` | `id uuid PK`, `actor_id uuid FK(profiles)`, `actor_role text`, `school_id uuid FK(schools)` (nullable for college-wide & cross-school events), `action text NOT NULL`, `entity text NOT NULL`, `entity_id text`, `before_json jsonb`, `after_json jsonb`, `ip_address text`, `user_agent text`, `created_at timestamptz NOT NULL` | `idx_audit_school_time (school_id, created_at DESC)`, `idx_audit_actor (actor_id, created_at DESC)` |

---

### 3.2 College-Wide Shared Defaults (`school_id uuid NULL` — Overridable per School if Enabled)

| Table | Ownership Rule | Key Columns & Indexes |
| :--- | :--- | :--- |
| `academic_years` | `school_id IS NULL` = college standard; non-null = school override | `id`, `school_id`, `name`, `start_date`, `end_date`, `is_current`, `is_archived` |
| `terms` | Follows `academic_year_id` / optional `school_id` override | `id`, `school_id`, `academic_year_id`, `name`, `term_number`, `start_date`, `end_date`, `is_current` |
| `holidays` | `school_id IS NULL` = college holiday; non-null = school-specific holiday | `id`, `school_id`, `holiday_date`, `title`, `holiday_type` |
| `grading_schemes` | `school_id IS NULL` = college grading rules; non-null = school override | `id`, `school_id`, `name`, `rules_json`, `is_default` |
| `certificate_templates` | `school_id IS NULL` = shared college template; non-null = school custom template | `id`, `school_id`, `name`, `template_type`, `template_html`, `is_active` |
| `omr_templates` | `school_id IS NULL` = global 20/50/100 OMR template; non-null = school custom template | `id`, `school_id`, `name`, `question_count`, `option_count`, `pin_digits`, `set_options`, `template_spec_json`, `is_global` |

---

### 3.3 School-Scoped Academic Structure, Timetable, Attendance & Leave

All tables below carry `school_id uuid NOT NULL REFERENCES public.schools(id)`:

| Domain | Tables & Purpose |
| :--- | :--- |
| **Structure & Curriculum** | `departments` (`school_id`, `name`, `code`, `hod_faculty_id`), `programs` (`school_id`, `department_id`, `name`, `code`, `duration_years`, `total_semesters`), `classes` (`school_id`, `program_id`, `academic_year_id`, `name`, `year_number`), `sections` (`school_id`, `class_id`, `name`, `capacity`, `class_teacher_faculty_id`), `subjects` (`school_id`, `department_id`, `name`, `code`, `type`, `credits`, `syllabus_summary`), `rooms` (`school_id`, `name`, `building`, `floor`, `capacity`), `program_subjects` (`school_id`, `program_id`, `study_year`, `term_number`, `subject_id`, `is_elective`), `syllabus_units`, `syllabus_progress`. |
| **Assignments & Enrollments** | `teaching_assignments` (`school_id`, `faculty_id`, `subject_id`, `section_id`, `term_id`, `is_cross_school`, `cross_school_request_id`), `class_enrollments` (`school_id`, `student_id`, `section_id`, `academic_year_id`, `roll_number`, `status`), `course_registrations` (`school_id`, `student_id`, `term_id`, `subject_id`, `registration_type`, `status`, `is_cross_school`, `cross_school_request_id`), `admission_applications`. |
| **Timetable & Calendar** | `timetable_slots`, `timetables` (unique slot clash protection per room, teacher across all schools via `UNIQUE(term_id, faculty_id, day_of_week, slot_id)`, and class section), `timetable_substitutions`, `academic_calendar_events`. |
| **Attendance & Leave** | `attendance_sessions` (with `idempotency_key`), `attendance_records`, `attendance_summary` (incremental trigger aggregate), `attendance_corrections`, `leave_requests`. |

*(Note: Faculty room/teacher timetable uniqueness checks across ALL schools so a visiting faculty member cannot be double-booked at the same period in School A and School B simultaneously.)*

---

### 3.4 Exams, Quizzes, Question Papers, OMR, LMS, Fees, Services & Facilities

All tables below transition `college_id` -> `school_id`:

| Domain | Tables |
| :--- | :--- |
| **Exams & Assessment** | `exams` (adds `super_admin_approved_by`, `super_admin_approved_at`, `pending_super_admin` status for optional gate), `exam_subjects`, `exam_marks`, `results`, `result_subjects`, `hall_tickets`, `revaluation_requests`, `exam_seating_allocations`, `invigilation_duties`, `backlog_registrations`. |
| **Papers & Quizzes** | `question_banks`, `questions`, `question_papers`, `model_papers`, `quizzes`, `quiz_questions`, `quiz_attempts`, `quiz_answers`. |
| **OMR Engine** | `omr_exams`, `omr_scan_batches`, `omr_scans`, `omr_results`. |
| **LMS & Mentoring** | `assignments`, `assignment_submissions`, `study_materials`, `mentor_groups`, `mentor_meetings`. |
| **Fees & Certificates** | `fee_structures`, `fee_allocations`, `fee_payments`, `issued_certificates`, `student_documents`, `document_requests`. |
| **AI & Communications** | `ai_study_sessions`, `announcements` (`school_id` NULL for institution-wide Super Admin notices), `announcement_reads`, `notifications`, `device_tokens`, `notification_rules`, `domain_events`, `import_jobs`, `feedback_surveys`, `feedback_responses`, `helpdesk_tickets`. |
| **Campus Facilities** | Institution-shared defaults (`school_id` nullable on catalog tables: `hostels`, `transport_routes`, `library_books`, `campus_clubs`, `placement_drives`, `scholarships`, plus school-scoped student allocations/activity tables: `hostel_rooms`, `hostel_allocations`, `hostel_mess_menus`, `hostel_gate_passes`, `hostel_feedback`, `transport_allocations`, `library_issues`, `campus_events`, `event_registrations`, `placement_applications`, `scholarship_applications`). |

---

## 4. Storage Buckets & Path Convention

| Bucket | Visibility | Path Convention | Notes |
| :--- | :--- | :--- | :--- |
| `college-logos` | Public Read | `institution/logo/{file}` or `{school_id}/logo/{file}` | Pre-login screen fetches `institution.logo_path`. |
| `profile-photos` | Private | `{school_id}/profiles/{user_id}/{file}` (or `institution/profiles/{user_id}/{file}` for Super Admin) | Enforces `school_id` folder match. |
| `student-documents` | Private | `{school_id}/students/{student_id}/{file}` | Scoped to student's school + Super Admin. |
| `model-papers` | Private | `{school_id}/model-papers/{subject_id}/{file}` | Open-elective students get signed URLs via Edge Function/RLS. |
| `question-papers` | Private | `{school_id}/question-papers/{paper_id}/{file}` | Faculty & School Admin within school. |
| `omr-scans` | Private | `{school_id}/omr/{omr_exam_id}/{scan_id}.png` | Faculty & School Admin within school. |
| `certificates` | Private | `{school_id}/certificates/{student_id}/{serial}.pdf` | Student & issuing school + Super Admin. |
| `receipts` | Private | `{school_id}/receipts/{payment_id}.pdf` | Paying student & issuing school. |
| `import-files` | Private | `{school_id}/imports/{job_id}/{file}` | School Admin / Super Admin only. |
| `assignments`, `study-materials` | Private | `{school_id}/lms/{entity_id}/{file}` | School-scoped + cross-school open-elective enrolled students. |
