# Catalyst: System Architecture Specification (Single-College, Multi-School)

Catalyst is a production-grade College Management System serving **one fixed College (Institution)** across **Android**, **iOS**, and **Web** (Chrome, Safari, Edge). It is engineered with **Flutter**, **Riverpod**, **go_router**, **Drift**, and **Supabase** (Postgres 17, Auth, Storage, Realtime, Edge Functions), backed by a containerized **Python FastAPI + OpenCV (`OMRChecker`)** service on **Google Cloud Run** and **Anthropic Claude** for syllabus-grounded AI exam preparation.

> **Structural Revision:** Earlier SaaS multi-college concepts (`colleges` creation, `college_code`, SaaS plans, trials, subscriptions, and billing) are removed. One Catalyst deployment belongs to **one college** internally subdivided into autonomous academic **Schools**.

---

## 1. Organizational Hierarchy

```text
College / Institution (single, fixed record: id = 1)
  └── Schools (e.g., School of Computer Science Engineering, School of Electrical Engineering)
        └── Departments (e.g., CSE, AI & ML, Cybersecurity)
              └── Programs (e.g., B.Tech CSE, M.Tech AI)
                    └── Classes & Sections (e.g., Year 3 - Section A)
                          └── Subjects, Students & Faculty
```

College-level policies (Academic Years, Terms, Holidays, Grading Schemes, Certificate Templates, OMR Templates) are defined once by **Super Admin** for the entire institution and optionally overridden by a School when permitted.

---

## 2. High-Level System Topology

```mermaid
flowchart TB
    subgraph Clients["Client Layer (Flutter 3.x - Android, iOS, Web)"]
        UI["FinScope Clean UI (CleanCard / Lucide / Iconsax)"]
        State["Riverpod Providers"]
        Router["go_router (Role + Maintenance + Password + Consent Guards)"]
        LocalDB["Drift (SQLite) Offline Queue & Cache"]
        Cam["Mobile Document Scanner / Web OMR Uploader"]
    end

    subgraph Supabase["Supabase Platform (Project: lccntisrpkyeeheduepi)"]
        Auth["Supabase Auth (Email/Pass + PIN Synthetic Email)"]
        PG["Postgres 17 (Institution Singleton + School-Scoped RLS + Audit Triggers)"]
        RT["Realtime (Whole-College & Per-School Maintenance, Alerts, OMR Status)"]
        Store["Storage Buckets ({school_id}/... & institution/)"]
        Edge["Edge Functions (Deno / TypeScript)"]
    end

    subgraph External["External Managed Services"]
        CloudRun["Google Cloud Run (Python FastAPI + OMRChecker)"]
        Claude["Anthropic Claude API (Syllabus AI Tutor)"]
        FCM["Firebase Cloud Messaging (Push Notifications)"]
        Sentry["Sentry (Telemetry & Crash Reporting)"]
    end

    Clients <-->|"HTTPS / WSS (Anon Key + User JWT)"| Supabase
    Clients -->|"Error Telemetry"| Sentry
    Edge -->|"Signed URL + Template JSON"| CloudRun
    Edge -->|"Sanitized Academic Context"| Claude
    Edge -->|"Device Token Push"| FCM
```

---

## 3. Roles & Responsibility Boundaries

| Role | System Code | Scope | Responsibilities |
| :--- | :--- | :--- | :--- |
| **Super Admin** | `super_admin` | Entire College (All Schools) | Chairperson / Principal. Owns `institution` branding & policies, creates/suspends `schools`, assigns/replaces/suspends `school_admin`s, sets per-school feature switches & quotas (`omr_enabled`, `ai_enabled`, `fees_enabled`, `max_students`, `max_faculty`), configures whole-college or single-school maintenance, defines shared academic years/terms/holidays/grading/OMR & certificate templates, compares all schools side-by-side, views all audits/data, approves cross-school workflows, and optionally holds final sign-off before exam results publish. |
| **School Admin** | `school_admin` | Own Assigned School ONLY | Dean / School Head. Creates & manages departments, programs, classes, sections, subjects, and teaching assignments inside their school; provisions/imports/manages school faculty & students; delegates HOD/Exam Controller capabilities via `faculty_permissions`; oversees timetables, attendance, leaves, exams, marks checking/publishing (subject to college final-approval toggle), certificates, fees, announcements, and audits inside their school only. Cannot read or mutate any other school. |
| **Faculty** | `faculty` | Own School (+ approved cross-school classes) | Views assigned sections & timetable, marks attendance (online/offline), manages class sections & section transfer requests, creates exams/quizzes/normal & OMR papers, enters marks, scans OMR sheets, manages LMS (assignments, materials, syllabus progress, mentees), handles leave & student leave approvals. Cross-school teaching requires an approved `cross_school_requests` record. |
| **Student** | `student` | Own Data (+ approved cross-school electives) | Logs in with **PIN + Password** (no college code). Views attendance/What-If, timetable, exam schedule/hall ticket, published results/SGPA/CGPA, model papers, timed quizzes, AI exam prep, fees/receipts, digital certificates, leave requests, LMS coursework, and campus services. |

---

## 4. Partitioning, Shared Defaults & Isolation Architecture

1. **Singleton Institution (`institution` & `institution_settings`, `id = 1`):**
   - Stores college name, tagline, logo path, contact info, PIN length/rules, college branding palette (`branding_json`), global maintenance lock, minimum app version, cross-school approval rules, override permissions, and optional Super Admin final result-publish gate (`require_super_admin_result_approval`).
   - Anonymous users read ONLY minimal public branding + `boot-status` fields so the login screen displays the college's logo, name, and colors before sign-in.
2. **School Partitioning (`school_id`):**
   - Every school-owned table carries `school_id uuid NOT NULL REFERENCES schools(id) ON DELETE RESTRICT` with a leading composite index `(school_id, ...)`.
   - RLS derives identity strictly from `auth.uid()` via `private.current_user_role()` and `private.current_user_school_id()` (`SECURITY DEFINER STABLE`), never trusting client-supplied IDs.
3. **College-Wide Shared Defaults & Controlled Overrides:**
   - Tables `academic_years`, `terms`, `holidays`, `grading_schemes`, `certificate_templates`, and `omr_templates` make `school_id` nullable (`NULL = college-wide policy created by Super Admin`).
   - All schools read college-wide rows (`school_id IS NULL`). A School Admin can insert/update school-specific overrides (`school_id = current_user_school_id()`) **only if** both `institution_settings.allow_school_policy_overrides = true` (or the per-school override flag on `schools`) is enabled.
4. **Campus-Wide Facilities vs School Scope:**
   - Physical/university facilities (`hostels`, `transport_routes`, `library_books`, `placement_drives`, `scholarships`, `campus_clubs`) support `school_id uuid NULL` (shared across the college, managed by Super Admin or designated coordinators) OR school-specific instances, while student allocations/applications (`hostel_allocations`, `transport_allocations`, `library_issues`, `placement_applications`, `scholarship_applications`) always record `school_id` for School Admin oversight.
5. **Cross-School Boundary Rules:**
   - Controlled exclusively via `cross_school_requests` (`student_transfer`, `visiting_faculty`, `open_elective`) approved by Super Admin or dual School Admins:
     - `visiting_faculty`: creates a cross-school `teaching_assignments` row (`is_cross_school = true`, `approved_request_id`). RLS grants the faculty member scoped `R/C/U` access strictly for that specific `(section_id, subject_id)` and enrolled students — never the rest of the partner school.
     - `open_elective`: links a student's `course_registrations` row to a host school's elective subject/section, granting read/submit access strictly for that subject's timetable, attendance, materials, quizzes, and exam marks.
     - `student_transfer`: atomic RPC `transfer_student_school` closes active enrollment in the source school, creates an active enrollment in the target school, updates `students.school_id` and `profiles.school_id`, and writes an immutable `audit_logs` entry.
6. **Database-Enforced Maintenance Mode & Suspension:**
   - Two scopes only:
     - **Whole College (`institution_settings.maintenance_enabled`):** blocks all `school_admin`, `faculty`, and `student` queries/mutations across every RLS policy and Edge Function. Super Admin remains 100% operational.
     - **Single School (`schools.maintenance_enabled` OR `schools.status = 'suspended'`):** blocks users belonging to that `school_id`. Other schools keep working uninterrupted.
   - Flutter listens to Supabase Realtime changes on `institution_settings` and the user's `schools` row to switch immediately to the maintenance screen with message & countdown.

---

## 5. Authentication, Bootstrap & Security Controls

1. **One-Time Super Admin Bootstrap:**
   - Public user self-registration (`/signup`) does **not** exist.
   - Edge Function `bootstrap-super-admin` creates the initial `super_admin` and sets `institution` name/branding **only when zero `super_admin` rows exist** in `profiles`. Subsequent users are provisioned exclusively by `super_admin` (creating `school_admin`s) or `school_admin` (creating `faculty` and `students`).
2. **Dual Login Flows:**
   - **Staff (`super_admin`, `school_admin`, `faculty`):** Email + Password via `auth-login`. Password recovery uses standard Supabase email recovery.
   - **Student (`student`):** **PIN Number + Password ONLY** (College Code input is completely removed). `students.pin_number` is globally unique across the entire college (`UNIQUE(pin_number)`).
   - **Synthetic Email Mapping in `auth-login`:** New student accounts map to `{pin_lowercase}@catalyst.internal` (auto-confirmed server-side). To preserve existing student credentials during migration, `auth-login` looks up `students.pin_number` (case-insensitive) via `service_role` -> resolves linked `profiles.email` in Postgres -> signs into GoTrue with that internal email + password.
3. **Security Hygiene:**
   - `must_change_password = true` locks navigation to `/force-password-change`.
   - `auth_attempts` enforces brute-force lockout per `(identifier, ip_address)` across 5 failed attempts (15 min lock).
   - `profiles.role` and `profiles.school_id` cannot be modified by non-privileged callers (`BEFORE UPDATE` anti-escalation trigger + Edge Function checks).
   - Read-only Super Admin support view (`impersonate-school`) inspects a target school with a mandatory audit log entry and permanent red impersonation banner.

---

## 6. Flutter Application Structure & Routing

```text
lib/
├── main_dev.dart / main_staging.dart / main_prod.dart
├── app/
│   ├── app.dart                  # MaterialApp.router, Theme, Institution branding, Maintenance listener
│   ├── flavors.dart              # Supabase URL/Anon Key, Sentry DSN, Min App Version
│   └── router/
│       └── app_router.dart       # /super-admin/*, /school-admin/*, /faculty/*, /student/*, /bootstrap
├── core/
│   ├── ui/                       # FinScope Clean UI + Iconsax/Lucide + Adaptive Shell
│   ├── network/                  # Supabase providers & Edge Function wrappers
│   ├── offline/                  # Drift SQLite attendance & OMR queues
│   └── l10n/                     # ARB localizations (en, te, hi)
└── features/
    ├── auth/                     # Pre-login college branding, Staff & PIN-only login, Bootstrap, Password change
    ├── super_admin/              # College dashboard (schools side-by-side), Schools manager, Institution settings, Cross-school approvals, Maintenance, Audits
    ├── school_admin/             # School setup wizard, People & bulk import, Academic structure, Timetable, Attendance, Exams, Settings
    ├── faculty/                  # Today workspace, Attendance, Teaching, Question bank, Quizzes, OMR, Cross-school assignments
    ├── student/                  # Home, Attendance & What-If, Timetable, Results, Quizzes, AI prep, Profile, Fees, Certificates
    ├── ecosystem/                # LMS, Admissions, Hostel & Transport, Library/Clubs/Placements/Scholarships, Student Services
    └── shared/                   # Announcements, Leave approvals, Notifications inbox, Account settings, Public Verify
```

- **Brand Display:** Sidebar top header dynamically renders `{Institution Short / School Code} | Catalyst` (e.g., `GGU | Catalyst` for Super Admin / College-wide, or `{SCHOOL_CODE} | Catalyst` inside a specific school context).
- **Login Screen:** Displays `institution.logo_path`, `institution.name`, and `institution.branding_json` colors fetched from `boot-status` without authentication.

---

## 7. Backend Edge Functions Inventory

| Edge Function | Caller Role | Purpose |
| :--- | :--- | :--- |
| `bootstrap-super-admin` | Unauthenticated (first run only) | One-time initialization: sets `institution` name/details and creates the first `super_admin` if none exists (`409 Conflict` thereafter). |
| `boot-status` | Anon or Authenticated | Returns `institution` public branding, global maintenance state, min app version, caller profile, `school_id`, `school_settings`/`schools` flags, and school maintenance/suspension state. |
| `auth-login` | Anon | Handles `staff` (email + password) and `pin` (**PIN + password only**), enforcing `auth_attempts` rate limits and looking up student internal auth email by PIN. |
| `create-school` | `super_admin` | Atomically creates a new row in `schools`, initializes feature limits/settings, provisions the initial `school_admin` auth user + profile + `admins` row, and logs `audit_logs` + `domain_events`. Rolls back cleanly on error. |
| `provision-user` | `super_admin`, `school_admin` | Creates `school_admin` (Super Admin only), `faculty`, or `student` (globally unique PIN) while enforcing per-school `max_students`/`max_faculty` quotas. |
| `bulk-import-users` | `super_admin`, `school_admin` | Validates & imports CSV/XLSX student or faculty batches scoped to `school_id` (`import_jobs`), enforcing quotas and PIN uniqueness across the college. |
| `reset-user-password` | `super_admin`, `school_admin`, permitted `faculty` | Generates temporary password reset, forces `must_change_password = true`, writes `audit_logs`. |
| `impersonate-school` | `super_admin` | Creates short-lived read-only support session for inspecting a specific school; logs every entry in `impersonation_sessions` and `audit_logs`. |
| `export-school-data` | `super_admin`, `school_admin` | Exports school snapshot JSON/CSV (all schools if Super Admin requests college snapshot, or single `school_id`). |
| `omr-process` | `faculty`, `school_admin` | Checks `schools.omr_enabled`, stores scan image in private `{school_id}/...` bucket, invokes Cloud Run `OMRChecker`, matches PIN against exam roster (supporting unmatched amber/red states & instant calculation), writes `omr_scans`. |
| `ai-exam-prep` | `student`, `faculty` | Checks `schools.ai_enabled` & daily `ai_study_sessions` limit, gathers syllabus & model paper context, calls Anthropic Claude, strips PII, persists study history. |
| `fee-receipt-generate` | `school_admin`, `student` | Builds verified institutional payment receipt payload scoped to `school_id` / own allocation. |
| `verify-certificate` | Public (Anon) | Public endpoint returning valid/revoked status, student name, school name, institution name, certificate title, and issue date from `verification_token` or `certificate_number`. |
| `process-events` | Internal `pg_cron` | Polls `domain_events` (`FOR UPDATE SKIP LOCKED`), applies notification rules, delivers FCM push + inbox notifications, tracks retries & dead letters. |
