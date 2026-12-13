# Catalyst: End-to-End System Flows (Single-College, Multi-School)

This specification defines the core runtime workflows across Flutter, Supabase Edge Functions, PostgreSQL RPCs, and external services under the **College (fixed) -> Schools -> Departments -> Programs -> Classes & Sections** model.

---

## Flow 1A: One-Time Super Admin Bootstrap & College Branding

```mermaid
sequenceDiagram
    participant App as Flutter App (/bootstrap or /login)
    participant Boot as Edge Fn: boot-status
    participant BS as Edge Fn: bootstrap-super-admin
    participant PG as Postgres (institution, profiles)

    App->>Boot: GET boot-status (no JWT)
    Boot->>PG: Read institution + institution_settings + count(super_admin)
    Boot-->>App: has_super_admin, college branding, maintenance_state
    alt has_super_admin == false
        App->>App: Redirect to /bootstrap
        App->>BS: POST college_name, short_code, super_admin email/password
        BS->>PG: Check zero super_admin rows (fail 409 if > 0)
        BS->>PG: Update institution (id=1), create Auth user + profiles(super_admin, school_id=null)
        BS-->>App: Bootstrap complete -> Sign in as Super Admin
    else has_super_admin == true
        App->>App: Render college-branded Login (Logo + Colors)
    end
```

---

## Flow 1B: School Creation & School Admin Assignment (Replaces Tenant Onboarding)

```mermaid
sequenceDiagram
    participant SA as Super Admin
    participant UI as /super-admin/schools
    participant EF as Edge Fn: create-school
    participant Auth as Supabase Auth
    participant PG as Postgres (schools, profiles, admins)

    SA->>UI: Submit school name, code, switches, quotas, & initial School Admin details
    UI->>EF: POST (JWT validated: role == super_admin)
    EF->>PG: Insert public.schools (feature flags, max_students/max_faculty, status=active)
    EF->>Auth: admin.createUser(admin_email, temp_password, app_metadata={role:school_admin, school_id})
    EF->>PG: Insert profiles(role=school_admin, school_id, must_change_password=true) + admins
    EF->>PG: Write audit_logs(school.created) + domain_events
    alt Any step fails
        EF->>Auth: Delete partial Auth user
        EF->>PG: Delete partial school row
        EF-->>UI: 400/500 clear error
    end
    EF-->>UI: Created school + Admin temporary credentials
    Note over SA,UI: School Admin signs in -> Forced password change -> School Setup Wizard
```

---

## Flow 2: Institution-to-School Academic Structure Chain

```mermaid
sequenceDiagram
    participant SA as Super Admin
    participant SchA as School Admin
    participant PG as Postgres

    SA->>PG: Create shared academic_years, terms, holidays, grading_schemes (school_id = NULL)
    SchA->>PG: Create departments (within own school_id)
    SchA->>PG: Create programs (linked to department & school_id)
    SchA->>PG: Create classes & sections (program + college academic_year + school_id)
    SchA->>PG: Create subjects & syllabus_units (school_id)
    SchA->>PG: Create teaching_assignments (faculty + subject + section + term + school_id)
    SchA->>PG: Schedule timetables (validates faculty free across ALL schools & room free)
```

---

## Flow 3: PIN-Only Student Auth & People Lifecycle

```mermaid
sequenceDiagram
    participant Stu as Student
    participant UI as /login/student (PIN + Password ONLY)
    participant AL as Edge Fn: auth-login
    participant PG as Postgres (auth_attempts, students, profiles)
    participant Auth as Supabase Auth

    UI->>AL: POST mode="pin", pin, password (NO college_code)
    AL->>PG: Check auth_attempts rate limit for pin + IP
    AL->>PG: Resolve students.pin_number (college-wide unique) -> profile.email
    AL->>Auth: signInWithPassword(resolved_email, password)
    alt Success
        AL->>PG: Reset auth_attempts, update last_login_at
        AL-->>UI: Session JWT (redirect to /force-password-change if must_change_password)
    else Failure
        AL->>PG: Increment auth_attempts (lock 15m after 5 failures)
        AL-->>UI: 401 Invalid PIN or Password / 429 Locked
    end
```

Provisioning (`provision-user`, `bulk-import-users`), section moves, `promote_class`, and graduation (`students.status = 'graduated'`) check school-level `max_students` / `max_faculty` quotas and college-wide `UNIQUE(pin_number)` before inserting.

---

## Flow 4: Attendance Capture -> Leave Excusal -> Outbox Notification

```mermaid
sequenceDiagram
    participant Fac as Faculty (Online or Drift Offline)
    participant RPC as RPC: save_attendance_batch
    participant PG as Postgres Triggers
    participant Cron as Edge Fn: process-events

    Fac->>RPC: Submit session_date, section_id, subject_id, records[], idempotency_key
    RPC->>PG: Verify faculty owns section OR holds approved cross_school visiting_faculty assignment
    RPC->>PG: Pre-mark students on approved leave as 'excused'
    RPC->>PG: Refresh attendance_summary -> check threshold -> emit domain_events('attendance.shortage')
    Cron->>PG: Poll domain_events FOR UPDATE SKIP LOCKED
    Cron->>PG: Create notifications row + dispatch FCM push
```

---

## Flow 5: Exam Marks -> Validation -> Optional Super Admin Sign-Off -> Publish

```mermaid
sequenceDiagram
    participant Fac as Faculty
    participant SchA as School Admin / Exam Controller
    participant SA as Super Admin
    participant PG as RPC: publish_exam

    Fac->>PG: Save exam_marks (draft) -> RPC submit_marks (submitted)
    SchA->>PG: Review anomalies -> RPC validate_marks (validated)
    SchA->>PG: Call publish_exam(exam_id)
    alt institution_settings.require_super_admin_result_approval == true AND SA not yet approved
        PG->>PG: Set exams.status = 'pending_super_admin' & notify Super Admin
        SA->>PG: Call super_admin_approve_exam(exam_id) -> status = 'published'
    else Direct School Publish Allowed
        PG->>PG: Lock marks, compute totals/grades/SGPA/CGPA/rank, write versioned results
    end
    PG->>PG: Emit domain_events('exam.published') -> notify students
```

---

## Flow 6: Question Paper -> OMR Scan -> Match & Instant Score

```mermaid
sequenceDiagram
    participant Fac as Faculty
    participant Store as Bucket: omr-scans ({school_id}/...)
    participant EF as Edge Fn: omr-process
    participant CR as Cloud Run (OMRChecker)
    participant PG as Postgres (omr_scans, exam_marks)

    Fac->>Store: Upload OMR sheet image
    Fac->>EF: Invoke omr-process(omr_exam_id, storage_path)
    EF->>PG: Verify caller school & schools.omr_enabled = true
    EF->>CR: Process sheet with canonical template JSON + answer keys
    CR-->>EF: Detected PIN, Set, Bubbles, Per-question score, Flags
    EF->>PG: Match detected_pin across college students (prioritize exam school/section; flag unmatched/red with calculated score preserved)
    Fac->>PG: Accept matched / manually reassigned scans -> insert draft exam_marks
```

---

## Flow 7: Leave Approvals & Faculty Substitutions

1. Student submits `leave_requests` (`school_id = caller school`). Mentor/Faculty (`can_approve_leave`) or School Admin approves via `decide_leave`, auto-excusing approved dates in attendance.
2. Faculty submits `leave_requests` (approved by School Admin) and can trigger `timetable_substitutions` cleanly inside the school.

---

## Flow 8: Fees & Receipts

School Admin defines `fee_structures` and generates `fee_allocations` per `school_id`. Manual (`record_fee_payment`) or online (`submit_online_fee_payment`) payments issue unique receipts stored under `receipts/{school_id}/...` via `fee-receipt-generate`.

---

## Flow 9: Certificates & Public Verification

School Admin issues certificates using either college-wide `certificate_templates` (`school_id IS NULL`) or custom school templates (if enabled). `verify-certificate` Edge Function verifies `verification_token` / `certificate_number` publicly and returns status, student name, school name, institution name, certificate title, and issue date.

---

## Flow 10: Events Outbox & Notifications (`process-events`)

Postgres triggers/RPCs append `school_id`-tagged events to `domain_events`. `pg_cron` invokes `process-events` (`FOR UPDATE SKIP LOCKED`) to emit `notifications`, push FCM tokens respecting mute categories, and track dead letters visible to Super Admin.

---

## Flow 11: Maintenance Mode & School Suspension

- `set_maintenance(scope='college' | 'school', target_school_id, enabled, message, ends_at)` updates either `institution_settings` (whole college) or `schools` (single school) and logs to `audit_logs`.
- RLS helper `private.is_blocked_by_maintenance` blocks non-super-admins on Postgres immediately; Realtime updates lock active Flutter screens seamlessly.

---

## Flow 12: Super Admin Support View ("View as School Admin")

`impersonate-school` creates a short-lived `impersonation_sessions` record for `target_school_id`, writes an immutable audit log entry, and renders `/school-admin` read-only beneath a permanent red banner showing which School is being inspected.

---

## Flow 13: Cross-School Workflows (Transfers, Visiting Faculty, Open Electives)

```mermaid
sequenceDiagram
    participant Req as Requester (Student/Faculty/Admin)
    participant PG as Postgres (cross_school_requests)
    participant Src as Source School Admin
    participant Tgt as Target School Admin
    participant SA as Super Admin

    Req->>PG: Insert cross_school_requests(type, source_school_id, target_school_id, ...)
    alt Both School Admins Required OR Either + SA Mode
        Src->>PG: Approve source side (source_approved_by)
        Tgt->>PG: Approve target side (target_approved_by)
    else Super Admin Direct Approval / Final Override
        SA->>PG: Approve & execute request (super_admin_decided_by)
    end
    Note over PG: RPC executes effect atomically + writes audit_logs:
    alt type == student_transfer
        PG->>PG: Close source enrollment -> update students.school_id & profiles.school_id -> create target enrollment
    else type == visiting_faculty
        PG->>PG: Insert teaching_assignments(school_id=target, is_cross_school=true, cross_school_request_id)
    else type == open_elective
        PG->>PG: Insert course_registrations(school_id=target, is_cross_school=true, cross_school_request_id)
    end
```
