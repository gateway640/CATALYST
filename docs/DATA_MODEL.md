# Catalyst: Database Schema & Data Model

All tables reside in the `public` schema of **PostgreSQL 17** (Supabase project `lccntisrpkyeeheduepi`). Schema evolution is strictly managed via sequential SQL migrations in `supabase/migrations/`.

---

## 1. Design Conventions

1. **Multi-Tenancy:** Every tenant-scoped table includes `college_id uuid NOT NULL REFERENCES colleges(id) ON DELETE RESTRICT` and a composite index beginning with `college_id`.
2. **Primary Keys:** `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`.
3. **Timestamps & Soft Delete:** `created_at timestamptz NOT NULL DEFAULT now()`, `updated_at timestamptz NOT NULL DEFAULT now()`, and `deleted_at timestamptz` on user-facing entities (restorable by admins; purged by scheduled retention job).
4. **Enums & Constraints:** Implemented via `CHECK` constraints or Postgres `ENUM` types for strict server-side validation.
5. **Auditability:** Sensitive tables attach an `AFTER INSERT OR UPDATE OR DELETE` trigger writing immutable rows into `audit_logs`.

---

## 2. Entity Relationship Diagram (Core Domain)

```mermaid
erDiagram
    COLLEGES ||--|| COLLEGE_SETTINGS : "has"
    COLLEGES ||--o{ PROFILES : "employs/enrolls"
    PROFILES ||--o| ADMINS : "role=college_admin"
    PROFILES ||--o| FACULTY : "role=faculty"
    PROFILES ||--o| STUDENTS : "role=student"

    COLLEGES ||--o{ ACADEMIC_YEARS : "defines"
    ACADEMIC_YEARS ||--o{ TERMS : "contains"
    COLLEGES ||--o{ DEPARTMENTS : "organizes"
    DEPARTMENTS ||--o{ PROGRAMS : "offers"
    PROGRAMS ||--o{ CLASSES : "has"
    ACADEMIC_YEARS ||--o{ CLASSES : "scoped_to"
    CLASSES ||--o{ SECTIONS : "splits_into"
    PROGRAMS ||--o{ SUBJECTS : "includes"

    FACULTY ||--o{ TEACHING_ASSIGNMENTS : "teaches"
    SUBJECTS ||--o{ TEACHING_ASSIGNMENTS : "taught_in"
    CLASSES ||--o{ TEACHING_ASSIGNMENTS : "assigned_to"
    TERMS ||--o{ TEACHING_ASSIGNMENTS : "during"

    STUDENTS ||--o{ CLASS_ENROLLMENTS : "enrolled_via"
    CLASSES ||--o{ CLASS_ENROLLMENTS : "contains"
    SECTIONS ||--o{ CLASS_ENROLLMENTS : "assigned_section"

    CLASSES ||--o{ TIMETABLE_SLOTS : "scheduled"
    ROOMS ||--o{ TIMETABLE_SLOTS : "hosts"
    FACULTY ||--o{ TIMETABLE_SLOTS : "conducts"

    CLASSES ||--o{ ATTENDANCE_SESSIONS : "tracks"
    ATTENDANCE_SESSIONS ||--o{ ATTENDANCE_RECORDS : "records"
    STUDENTS ||--o{ ATTENDANCE_RECORDS : "marked"

    CLASSES ||--o{ EXAMS : "assessed_by"
    EXAMS ||--o{ EXAM_MARKS : "scores"
    EXAMS ||--o| OMR_EXAMS : "optional_omr"
    OMR_EXAMS ||--o{ OMR_SCANS : "evaluates"
```

---

## 3. Table Catalog

### 3.1 Platform, Tenants & Identity

| Table | Key Columns & Constraints | Indexes |
| :--- | :--- | :--- |
| `platform_settings` | `id int PK DEFAULT 1 CHECK (id = 1)`, `maintenance_enabled bool`, `maintenance_message text`, `maintenance_ends_at timestamptz`, `min_app_version text`, `platform_announcement text`, `updated_by uuid FK(profiles)`, `updated_at timestamptz` | Singleton row (`id = 1`) |
| `colleges` | `id uuid PK`, `name text NOT NULL`, `code text UNIQUE NOT NULL` (lowercase alphanumeric, e.g. `aec`), `logo_path text`, `address text`, `contact_email text`, `contact_phone text`, `pin_length int DEFAULT 10`, `attendance_threshold_pct numeric(5,2) DEFAULT 75.00`, `attendance_edit_window_hours int DEFAULT 24`, `deleted_at timestamptz` | `UNIQUE(code)`, `idx_colleges_active (deleted_at)` |
| `college_settings` | `college_id uuid PK FK(colleges)`, `status text CHECK (status IN ('active','suspended','expired'))`, `plan text DEFAULT 'trial'`, `trial_ends_at timestamptz`, `omr_enabled bool DEFAULT false`, `ai_enabled bool DEFAULT false`, `quizzes_enabled bool DEFAULT true`, `fees_enabled bool DEFAULT true`, `certificates_enabled bool DEFAULT true`, `max_students int DEFAULT 500`, `max_faculty int DEFAULT 50`, `storage_quota_mb int DEFAULT 2048`, `maintenance_enabled bool DEFAULT false`, `maintenance_message text`, `maintenance_ends_at timestamptz` | `idx_college_settings_status (status)` |
| `profiles` | `id uuid PK FK(auth.users) ON DELETE CASCADE`, `role text NOT NULL CHECK (role IN ('super_admin','college_admin','faculty','student'))`, `college_id uuid FK(colleges)` (`CHECK ((role = 'super_admin' AND college_id IS NULL) OR (role <> 'super_admin' AND college_id IS NOT NULL))`), `full_name text NOT NULL`, `email text`, `phone text`, `avatar_path text`, `status text CHECK (status IN ('active','suspended','invited'))`, `must_change_password bool DEFAULT true`, `last_login_at timestamptz`, `consent_accepted_at timestamptz`, `deleted_at timestamptz` | `idx_profiles_college_role (college_id, role)`, `idx_profiles_email (email)` |
| `admins` | `id uuid PK FK(profiles)`, `college_id uuid NOT NULL FK(colleges)`, `designation text`, `is_primary bool DEFAULT false` | `idx_admins_college (college_id)` |
| `faculty` | `id uuid PK FK(profiles)`, `college_id uuid NOT NULL FK(colleges)`, `employee_code text NOT NULL`, `department_id uuid FK(departments)`, `designation text`, `qualification text`, `joined_on date`, `deleted_at timestamptz` | `UNIQUE(college_id, employee_code)`, `idx_faculty_college_dept (college_id, department_id)` |
| `faculty_permissions` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `faculty_id uuid NOT NULL FK(faculty)`, `permission text NOT NULL CHECK (permission IN ('hod','exam_controller','approve_student_leave','transfer_students','manage_timetable'))`, `department_id uuid FK(departments)` (nullable), `granted_by uuid FK(profiles)` | `UNIQUE(college_id, faculty_id, permission, department_id)` |
| `students` | `id uuid PK FK(profiles)`, `college_id uuid NOT NULL FK(colleges)`, `pin_no text NOT NULL`, `roll_no text`, `admission_no text`, `dob date`, `gender text CHECK (gender IN ('male','female','other'))`, `guardian_name text`, `guardian_phone text`, `address text`, `photo_path text`, `current_class_id uuid FK(classes)`, `current_section_id uuid FK(sections)`, `status text CHECK (status IN ('active','graduated','transferred','dropped','suspended'))`, `joined_on date`, `deleted_at timestamptz` | `UNIQUE(college_id, pin_no)`, `idx_students_college_class (college_id, current_class_id, current_section_id)` |
| `auth_attempts` | `id uuid PK`, `identifier text NOT NULL`, `ip_address inet`, `failed_count int DEFAULT 0`, `locked_until timestamptz`, `last_attempt_at timestamptz` | `UNIQUE(identifier, ip_address)` |

---

### 3.2 Academic Structure & Enrollment

| Table | Key Columns & Constraints | Indexes |
| :--- | :--- | :--- |
| `academic_years` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `name text NOT NULL` (e.g. `2026-2027`), `start_date date NOT NULL`, `end_date date NOT NULL`, `is_current bool DEFAULT false`, `is_archived bool DEFAULT false` | `UNIQUE(college_id, name)`, `idx_acad_years_college (college_id, is_current)` |
| `terms` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `academic_year_id uuid NOT NULL FK(academic_years)`, `name text NOT NULL` (e.g. `Semester 1`), `sequence_no int NOT NULL`, `start_date date`, `end_date date`, `is_current bool DEFAULT false` | `UNIQUE(college_id, academic_year_id, sequence_no)` |
| `departments` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `name text NOT NULL`, `code text NOT NULL`, `hod_faculty_id uuid FK(faculty)`, `deleted_at timestamptz` | `UNIQUE(college_id, code)` |
| `programs` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `department_id uuid NOT NULL FK(departments)`, `name text NOT NULL` (`B.Tech CSE`), `code text NOT NULL`, `duration_years int NOT NULL CHECK (duration_years > 0)`, `deleted_at timestamptz` | `UNIQUE(college_id, code)` |
| `classes` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `program_id uuid NOT NULL FK(programs)`, `academic_year_id uuid NOT NULL FK(academic_years)`, `year_of_study int NOT NULL`, `name text NOT NULL` (`CSE - Year 2`), `deleted_at timestamptz` | `UNIQUE(college_id, program_id, academic_year_id, year_of_study, name)` |
| `sections` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `class_id uuid NOT NULL FK(classes)`, `name text NOT NULL` (`A`, `B`), `capacity int`, `created_by uuid FK(profiles)` | `UNIQUE(college_id, class_id, name)` |
| `subjects` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `department_id uuid FK(departments)`, `code text NOT NULL`, `name text NOT NULL`, `credits numeric(4,2) DEFAULT 3.0`, `subject_type text CHECK (subject_type IN ('theory','lab','elective','project'))`, `syllabus_json jsonb`, `syllabus_file_path text`, `deleted_at timestamptz` | `UNIQUE(college_id, code)` |
| `teaching_assignments` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `faculty_id uuid NOT NULL FK(faculty)`, `subject_id uuid NOT NULL FK(subjects)`, `class_id uuid NOT NULL FK(classes)`, `section_id uuid FK(sections)` (null = all sections), `term_id uuid NOT NULL FK(terms)` | `UNIQUE(college_id, faculty_id, subject_id, class_id, section_id, term_id)`, `idx_ta_faculty (college_id, faculty_id)` |
| `class_enrollments` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `student_id uuid NOT NULL FK(students)`, `academic_year_id uuid NOT NULL FK(academic_years)`, `class_id uuid NOT NULL FK(classes)`, `section_id uuid FK(sections)`, `status text CHECK (status IN ('active','promoted','transferred','completed'))`, `enrolled_at timestamptz`, `ended_at timestamptz` | `idx_enroll_college_student (college_id, student_id)`, `idx_enroll_class (college_id, class_id, status)` |
| `rooms` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `name text NOT NULL`, `building text`, `capacity int`, `room_type text CHECK (room_type IN ('classroom','lab','hall'))` | `UNIQUE(college_id, name)` |

---

### 3.3 Timetable, Attendance & Leave

| Table | Key Columns & Constraints | Indexes & Integrity |
| :--- | :--- | :--- |
| `timetable_slots` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `term_id uuid NOT NULL FK(terms)`, `class_id uuid NOT NULL FK(classes)`, `section_id uuid FK(sections)`, `day_of_week int NOT NULL CHECK (day_of_week BETWEEN 1 AND 7)`, `period_no int NOT NULL CHECK (period_no > 0)`, `start_time time NOT NULL`, `end_time time NOT NULL`, `subject_id uuid NOT NULL FK(subjects)`, `faculty_id uuid NOT NULL FK(faculty)`, `room_id uuid FK(rooms)`, `is_published bool DEFAULT false` | **Clash Prevention Triggers/Constraints:**<br>1. `UNIQUE(college_id, term_id, faculty_id, day_of_week, period_no)` (Teacher cannot be in 2 places)<br>2. `UNIQUE(college_id, term_id, room_id, day_of_week, period_no)` (Room clash)<br>3. `UNIQUE(college_id, term_id, class_id, section_id, day_of_week, period_no)` (Class clash) |
| `holidays` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `date date NOT NULL`, `title text NOT NULL`, `holiday_type text CHECK (holiday_type IN ('public','college','exam_prep'))` | `UNIQUE(college_id, date)` |
| `academic_calendar_events` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `term_id uuid FK(terms)`, `title text NOT NULL`, `description text`, `start_at timestamptz NOT NULL`, `end_at timestamptz NOT NULL`, `event_type text` | `idx_calendar_college_date (college_id, start_at)` |
| `attendance_sessions` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `term_id uuid NOT NULL FK(terms)`, `class_id uuid NOT NULL FK(classes)`, `section_id uuid FK(sections)`, `subject_id uuid NOT NULL FK(subjects)`, `session_date date NOT NULL`, `period_no int NOT NULL`, `taken_by uuid NOT NULL FK(profiles)`, `idempotency_key uuid`, `locked_at timestamptz` | `UNIQUE(college_id, class_id, section_id, subject_id, session_date, period_no)`, `UNIQUE(college_id, idempotency_key)` |
| `attendance_records` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `session_id uuid NOT NULL FK(attendance_sessions) ON DELETE CASCADE`, `student_id uuid NOT NULL FK(students)`, `status text NOT NULL CHECK (status IN ('present','absent','late','excused'))`, `remark text`, `updated_by uuid FK(profiles)` | `UNIQUE(college_id, session_id, student_id)`, `idx_att_rec_student (college_id, student_id)` |
| `leave_requests` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `requester_id uuid NOT NULL FK(profiles)`, `requester_role text NOT NULL CHECK (requester_role IN ('student','faculty'))`, `leave_type text NOT NULL`, `from_date date NOT NULL`, `to_date date NOT NULL`, `reason text NOT NULL`, `attachment_path text`, `status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected','cancelled'))`, `reviewed_by uuid FK(profiles)`, `review_comment text`, `reviewed_at timestamptz` | `idx_leave_college_status (college_id, status, requester_role)` |

---

### 3.4 Exams, Grading, Question Banks, Quizzes & OMR

| Table | Key Columns & Constraints | Indexes |
| :--- | :--- | :--- |
| `grading_schemes` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `name text NOT NULL`, `is_default bool DEFAULT false`, `rules_json jsonb NOT NULL` (grade letter, min/max %, grade_point, pass_flag) | `idx_grading_college (college_id)` |
| `exams` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `term_id uuid NOT NULL FK(terms)`, `class_id uuid NOT NULL FK(classes)`, `section_id uuid FK(sections)`, `subject_id uuid NOT NULL FK(subjects)`, `title text NOT NULL`, `exam_type text CHECK (exam_type IN ('internal','midterm','final','quiz','practice'))`, `max_marks numeric(6,2) NOT NULL`, `pass_marks numeric(6,2) NOT NULL`, `exam_date date`, `duration_minutes int`, `status text DEFAULT 'draft' CHECK (status IN ('draft','scheduled','marks_submitted','validated','published','closed'))`, `created_by uuid FK(profiles)`, `published_at timestamptz` | `idx_exams_college_class (college_id, class_id, status)` |
| `exam_marks` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `exam_id uuid NOT NULL FK(exams) ON DELETE CASCADE`, `student_id uuid NOT NULL FK(students)`, `marks_obtained numeric(6,2)`, `is_absent bool DEFAULT false`, `remarks text`, `entered_by uuid FK(profiles)`, `validated_by uuid FK(profiles)`, `edit_reason text` | `UNIQUE(college_id, exam_id, student_id)` |
| `results` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `term_id uuid NOT NULL FK(terms)`, `student_id uuid NOT NULL FK(students)`, `version int NOT NULL DEFAULT 1`, `sgpa numeric(4,2)`, `cgpa numeric(4,2)`, `total_marks numeric(8,2)`, `percentage numeric(5,2)`, `verdict text CHECK (verdict IN ('pass','fail','withheld'))`, `published_at timestamptz`, `report_card_path text` | `UNIQUE(college_id, term_id, student_id, version)` |
| `hall_tickets` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `term_id uuid NOT NULL FK(terms)`, `student_id uuid NOT NULL FK(students)`, `ticket_no text NOT NULL`, `file_path text`, `issued_at timestamptz` | `UNIQUE(college_id, term_id, student_id)` |
| `question_banks` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `subject_id uuid NOT NULL FK(subjects)`, `title text NOT NULL`, `created_by uuid FK(profiles)` | `idx_qbank_college_subj (college_id, subject_id)` |
| `questions` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `bank_id uuid NOT NULL FK(question_banks) ON DELETE CASCADE`, `question_text text NOT NULL`, `question_type text CHECK (question_type IN ('mcq','short','long','true_false','numeric'))`, `marks numeric(5,2) NOT NULL`, `difficulty text CHECK (difficulty IN ('easy','medium','hard'))`, `topic text`, `options_json jsonb`, `correct_answer jsonb`, `explanation text` | `idx_questions_bank (college_id, bank_id)` |
| `question_papers` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `subject_id uuid NOT NULL FK(subjects)`, `class_id uuid FK(classes)`, `title text NOT NULL`, `kind text NOT NULL CHECK (kind IN ('normal','omr'))`, `sections_json jsonb NOT NULL`, `instructions text`, `version int DEFAULT 1`, `pdf_path text`, `created_by uuid FK(profiles)` | `idx_qpapers_college (college_id, subject_id)` |
| `model_papers` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `class_id uuid NOT NULL FK(classes)`, `subject_id uuid NOT NULL FK(subjects)`, `academic_year text`, `title text NOT NULL`, `file_path text NOT NULL`, `visibility text CHECK (visibility IN ('students','faculty_only'))`, `uploaded_by uuid FK(profiles)` | `idx_mpapers_college_class (college_id, class_id, subject_id)` |
| `quizzes` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `class_id uuid NOT NULL FK(classes)`, `section_id uuid FK(sections)`, `subject_id uuid NOT NULL FK(subjects)`, `title text NOT NULL`, `duration_minutes int NOT NULL`, `max_attempts int DEFAULT 1`, `shuffle_questions bool DEFAULT true`, `result_mode text CHECK (result_mode IN ('instant','delayed'))`, `starts_at timestamptz`, `ends_at timestamptz`, `is_published bool DEFAULT false`, `created_by uuid FK(profiles)` | `idx_quizzes_college_class (college_id, class_id)` |
| `quiz_questions` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `quiz_id uuid NOT NULL FK(quizzes) ON DELETE CASCADE`, `question_id uuid FK(questions)`, `custom_question_json jsonb`, `order_index int NOT NULL`, `marks numeric(5,2) NOT NULL` | `idx_qq_quiz (college_id, quiz_id)` |
| `quiz_attempts` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `quiz_id uuid NOT NULL FK(quizzes)`, `student_id uuid NOT NULL FK(students)`, `attempt_no int NOT NULL`, `started_at timestamptz NOT NULL`, `submitted_at timestamptz`, `score numeric(6,2)`, `status text CHECK (status IN ('in_progress','submitted','graded'))` | `UNIQUE(college_id, quiz_id, student_id, attempt_no)` |
| `quiz_answers` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `attempt_id uuid NOT NULL FK(quiz_attempts) ON DELETE CASCADE`, `quiz_question_id uuid NOT NULL FK(quiz_questions)`, `selected_answer jsonb`, `is_correct bool`, `marks_awarded numeric(5,2)` | `UNIQUE(college_id, attempt_id, quiz_question_id)` |
| `omr_templates` | `id uuid PK`, `college_id uuid FK(colleges)` (null = global template), `name text NOT NULL`, `question_count int CHECK (question_count IN (20,50,100))`, `option_count int CHECK (option_count IN (4,5))`, `pin_digits int NOT NULL`, `template_json jsonb NOT NULL`, `is_global bool DEFAULT false` | `idx_omr_tpl_college (college_id, is_global)` |
| `omr_exams` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `exam_id uuid UNIQUE NOT NULL FK(exams)`, `template_id uuid NOT NULL FK(omr_templates)`, `answer_keys_json jsonb NOT NULL` (`{"A": [...], "B": [...]}`), `marking_scheme_json jsonb NOT NULL` | `idx_omr_exams_college (college_id)` |
| `omr_scans` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `omr_exam_id uuid NOT NULL FK(omr_exams)`, `image_path text NOT NULL`, `status text CHECK (status IN ('queued','processing','matched','unmatched','flagged','approved','rejected'))`, `detected_pin text`, `detected_set text`, `matched_student_id uuid FK(students)`, `raw_detection_json jsonb`, `flags_json jsonb`, `confidence_score numeric(4,3)`, `scanned_by uuid FK(profiles)` | `idx_omr_scans_exam (college_id, omr_exam_id, status)` |
| `omr_results` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `scan_id uuid UNIQUE NOT NULL FK(omr_scans) ON DELETE CASCADE`, `omr_exam_id uuid NOT NULL FK(omr_exams)`, `student_id uuid NOT NULL FK(students)`, `correct_count int`, `incorrect_count int`, `unmarked_count int`, `total_score numeric(6,2)`, `per_question_json jsonb`, `pushed_to_marks bool DEFAULT false` | `UNIQUE(college_id, omr_exam_id, student_id)` |

---

### 3.5 Certificates, Fees, AI, Notifications & Audit

| Table | Key Columns & Constraints | Indexes |
| :--- | :--- | :--- |
| `certificate_templates` | `id uuid PK`, `college_id uuid FK(colleges)` (null = global), `name text NOT NULL`, `cert_type text NOT NULL`, `layout_json jsonb NOT NULL`, `is_global bool DEFAULT false` | `idx_cert_tpl (college_id, is_global)` |
| `certificates` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `template_id uuid NOT NULL FK(certificate_templates)`, `student_id uuid NOT NULL FK(students)`, `cert_type text NOT NULL`, `serial_no text UNIQUE NOT NULL`, `qr_token uuid UNIQUE NOT NULL DEFAULT gen_random_uuid()`, `file_path text NOT NULL`, `status text DEFAULT 'issued' CHECK (status IN ('issued','revoked'))`, `issued_by uuid FK(profiles)`, `issued_at timestamptz`, `revoked_at timestamptz`, `revoke_reason text` | `idx_certs_college_student (college_id, student_id)`, `UNIQUE(serial_no)`, `UNIQUE(qr_token)` |
| `fee_structures` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `academic_year_id uuid NOT NULL FK(academic_years)`, `program_id uuid FK(programs)`, `class_id uuid FK(classes)`, `title text NOT NULL`, `amount numeric(12,2) NOT NULL CHECK (amount >= 0)`, `due_date date` | `idx_fee_struct_college (college_id, academic_year_id)` |
| `fee_payments` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `student_id uuid NOT NULL FK(students)`, `fee_structure_id uuid NOT NULL FK(fee_structures)`, `amount_paid numeric(12,2) NOT NULL CHECK (amount_paid > 0)`, `payment_mode text CHECK (payment_mode IN ('cash','cheque','bank_transfer','upi_manual','online'))`, `reference_no text`, `receipt_no text NOT NULL`, `receipt_path text`, `recorded_by uuid FK(profiles)`, `paid_at timestamptz NOT NULL` | `UNIQUE(college_id, receipt_no)`, `idx_fee_pay_student (college_id, student_id)` |
| `student_documents` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `student_id uuid NOT NULL FK(students)`, `doc_type text NOT NULL`, `title text NOT NULL`, `file_path text NOT NULL`, `file_size_bytes bigint`, `uploaded_by uuid FK(profiles)` | `idx_sdocs_student (college_id, student_id)` |
| `announcements` | `id uuid PK`, `college_id uuid FK(colleges)` (null = platform-wide), `scope text NOT NULL CHECK (scope IN ('platform','college','class','section'))`, `target_class_id uuid FK(classes)`, `target_section_id uuid FK(sections)`, `title text NOT NULL`, `body text NOT NULL`, `attachment_path text`, `created_by uuid FK(profiles)`, `published_at timestamptz` | `idx_ann_college_scope (college_id, scope, published_at DESC)` |
| `notifications` | `id uuid PK`, `college_id uuid FK(colleges)`, `user_id uuid NOT NULL FK(profiles)`, `category text NOT NULL`, `title text NOT NULL`, `body text NOT NULL`, `data_json jsonb`, `is_read bool DEFAULT false`, `created_at timestamptz` | `idx_notif_user_unread (user_id, is_read, created_at DESC)` |
| `device_tokens` | `id uuid PK`, `college_id uuid FK(colleges)`, `user_id uuid NOT NULL FK(profiles)`, `token text NOT NULL`, `platform text CHECK (platform IN ('android','ios','web'))`, `muted_categories text[] DEFAULT '{}'` | `UNIQUE(user_id, token)` |
| `ai_usage` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `user_id uuid NOT NULL FK(profiles)`, `usage_date date NOT NULL DEFAULT CURRENT_DATE`, `request_count int DEFAULT 0`, `tokens_used int DEFAULT 0` | `UNIQUE(college_id, user_id, usage_date)` |
| `import_jobs` | `id uuid PK`, `college_id uuid NOT NULL FK(colleges)`, `job_type text CHECK (job_type IN ('students','faculty','marks'))`, `file_path text NOT NULL`, `status text CHECK (status IN ('queued','processing','completed','failed'))`, `total_rows int`, `success_rows int`, `error_rows int`, `errors_json jsonb`, `created_by uuid FK(profiles)` | `idx_import_college (college_id, created_at DESC)` |
| `audit_logs` | `id uuid PK`, `actor_id uuid FK(profiles)`, `actor_role text`, `college_id uuid FK(colleges)`, `action text NOT NULL`, `entity text NOT NULL`, `entity_id text`, `before_json jsonb`, `after_json jsonb`, `ip_address inet`, `user_agent text`, `created_at timestamptz NOT NULL DEFAULT now()` | `idx_audit_college_time (college_id, created_at DESC)`, `idx_audit_actor (actor_id, created_at DESC)`<br>*(Append-only: UPDATE & DELETE revoked for all roles)* |

---

## 4. Database Views & Aggregates

1. **`v_student_attendance_summary`:** Computes `total_sessions`, `present_count`, `excused_count`, `attendance_pct` per `(college_id, student_id, subject_id, term_id)` and flags `is_shortage = (attendance_pct < college.attendance_threshold_pct)`.
2. **`v_college_usage_metrics`:** Aggregates active students, active faculty, and total storage bytes per `college_id` for Super Admin analytics and quota enforcement.

---

## 5. Storage Buckets & Path Convention

All buckets except `college-logos` are **private** and enforce strict RLS path matching (`(storage.foldername(name))[1] = current_user_college_id()::text`) alongside storage quota checks.

| Bucket Name | Visibility | Path Convention | Max File Size |
| :--- | :--- | :--- | :--- |
| `college-logos` | Public Read | `{college_id}/logo/{file}` | 2 MB (PNG/JPG/WebP) |
| `profile-photos` | Private (Signed URL) | `{college_id}/profiles/{user_id}/{file}` | 3 MB (JPG/PNG) |
| `student-documents` | Private (Signed URL) | `{college_id}/students/{student_id}/{file}` | 10 MB (PDF/JPG/PNG) |
| `model-papers` | Private (Signed URL) | `{college_id}/model-papers/{subject_id}/{file}` | 25 MB (PDF) |
| `question-papers` | Private (Signed URL) | `{college_id}/question-papers/{paper_id}/{file}` | 15 MB (PDF) |
| `omr-scans` | Private (Signed URL) | `{college_id}/omr/{omr_exam_id}/{scan_id}.jpg` | 10 MB (JPG/PNG) |
| `certificates` | Private (Signed URL) | `{college_id}/certificates/{student_id}/{serial}.pdf` | 5 MB (PDF) |
| `import-files` | Private (Admin only) | `{college_id}/imports/{job_id}/{file}` | 15 MB (CSV/XLSX) |
