# Catalyst: Phased Implementation Roadmap & Verification Plan

Catalyst is delivered in **9 sequential, testable phases** (following Phase 0 planning). No phase is considered complete until its automated unit, widget, integration, pgTAP database security tests, `flutter analyze`, and Web + Android release builds pass.

---

## Phase 0: Discovery, Architecture & Design (Current)
- **Deliverables:**
  - `docs/DECISIONS.md` (Product & technical ADRs)
  - `docs/DESIGN_SYSTEM.md` (`unslop`-aligned visual language & `catalyst_ui` mapping)
  - `docs/OMR_DESIGN.md` (OMRChecker MIT license verification, FastAPI Cloud Run design, template schema)
  - `docs/ARCHITECTURE.md` (Multi-tenancy, Auth, Offline Drift, Edge Functions, CI/CD)
  - `docs/DATA_MODEL.md` (Full Postgres 17 schema, ER diagram, storage buckets)
  - `docs/PERMISSIONS.md` (Role x Table x Action matrix & RLS enforcement)
  - `docs/ROADMAP.md` (Phased plan & open sign-off questions)
- **Exit Gate:** User approval of all Phase 0 architecture & design documents.

---

## Phase 1: Foundation, Identity, Core UI & Maintenance Mode
- **Flutter & Tooling:**
  - Configure `dev`, `staging`, `prod` flavors (`flavors.dart`, entrypoints, Android `flavorDimensions`, Web `--dart-define`).
  - Configure dependencies: `flutter_riverpod`, `riverpod_annotation`, `go_router`, `supabase_flutter`, `freezed`, `json_serializable`, `drift`, `flutter_localizations`, `sentry_flutter`.
  - Build core `catalyst_ui` library (`lib/core/ui/`): theme tokens (Graphite Light/Dark), adaptive shell (`BottomNav` / `NavigationRail` / `Sidebar`), buttons, inputs, paginated sortable data table, cards, stat metrics, dialogs, bottom sheets, empty/error/offline/skeleton states, toasts.
  - Localization scaffolding (`app_en.arb`, `app_te.arb`, `app_hi.arb` stubs).
  - Privacy Policy, Terms & Student Consent screens.
- **Database & Backend:**
  - `supabase/migrations/0001_foundation.sql`: `platform_settings`, `colleges`, `college_settings`, `profiles`, `admins`, `auth_attempts`, `audit_logs`, RLS helpers (`current_user_role`, `current_user_college_id`, `is_blocked_by_maintenance`), anti-escalation triggers, audit triggers.
  - Edge Functions: `provision-user`, `reset-user-password`, `impersonate-college`.
  - `supabase/seed.sql` (strictly dev-only seed data).
- **Features:**
  - Dual login: Staff (Email + Password) and Student (`College Code + PIN + Password` -> `{pin}@{college_code}.catalyst.app`).
  - Forced password change on first login (`must_change_password`).
  - Super Admin App: Platform dashboard, Create/Edit/Suspend/Soft-delete College, Assign/Reassign College Admin, Feature Flags & Quotas, Global & Per-College Maintenance Mode toggle + Realtime client lock screen, Min App Version gate, Audit log viewer.
- **CI/CD & Verification:**
  - GitHub Actions workflow (`analyze`, `test`, `pgTAP`, `build web`, `build apk`).
  - pgTAP tests for tenant isolation, role escalation prevention, and database-level maintenance blocking.

---

## Phase 2: Academic Structure & People Management
- **Database:**
  - `0002_academic_people.sql`: `academic_years`, `terms`, `departments`, `programs`, `classes`, `sections`, `subjects`, `teaching_assignments`, `faculty`, `faculty_permissions`, `students`, `class_enrollments`, `rooms`, `student_documents`, `import_jobs` + storage buckets (`college-logos`, `profile-photos`, `student-documents`, `import-files`).
  - Database triggers enforcing `max_students` & `max_faculty` quotas from `college_settings`.
- **Backend:**
  - Edge Function `bulk-import-users` (CSV/XLSX validation, transactional provisioning, per-row error reporting).
- **Features:**
  - **College Admin:** First-login Setup Wizard (College profile -> Academic Year & Terms -> Departments -> Programs -> Classes & Sections -> Subjects -> Attendance threshold).
  - **College Admin:** Faculty management (create, bulk import, assign subjects/classes, grant HOD/Exam Controller permissions, deactivate/restore).
  - **College Admin:** Student management (create, bulk import with preview, filter/search, move sections/classes, bulk class promotion, archive academic year, documents, ID card PDF export, CSV/Excel export).
  - **Faculty:** View assigned classes & students, manage sections within assigned classes, request/perform student transfers.

---

## Phase 3: Timetable, Attendance & Leave Management
- **Database:**
  - `0003_timetable_attendance_leave.sql`: `timetable_slots` (with faculty/room/class clash constraints & triggers), `holidays`, `academic_calendar_events`, `attendance_sessions`, `attendance_records`, `leave_requests`, `v_student_attendance_summary` view, and edit-window lock/audit rules.
- **Offline Queue (Drift):**
  - Local SQLite tables for assigned rosters and `offline_attendance_queue` with idempotency keys and locked-session conflict detection.
- **Features:**
  - **College Admin:** Drag-and-drop Timetable Builder (by class & by faculty) with live clash warnings, copy week, publish, PDF export; Holidays & Academic Calendar; Attendance overview, defaulters list, correction approvals; Faculty & Student leave approvals.
  - **Faculty:** "Today" dashboard (periods, pending attendance, approvals), 1-tap attendance marking (`Mark All Present`, offline queue sync, edit within allowed window), submit own leave, approve student leave (when permitted).
  - **Student:** Home dashboard (today's timetable, attendance summary), subject-wise attendance & calendar view, shortage alerts, leave request submission & tracking.

---

## Phase 4: Exams, Grading, Results & Model Papers
- **Database:**
  - `0004_exams_results.sql`: `grading_schemes`, `exams`, `exam_marks`, `results`, `hall_tickets`, `model_papers` + `model-papers` storage bucket + mark-validation audit triggers.
- **Features:**
  - **College Admin:** Grading scheme configuration (SGPA/CGPA rules, pass/fail thresholds), exam scheduling, mark validation & result publishing, report card & hall ticket PDF generation, exam analytics (pass %, toppers, subject averages), model paper oversight.
  - **Faculty:** Create internal/midterm exams, desktop keyboard-navigable marks entry grid, submit for validation, upload model papers per class/subject with visibility control.
  - **Student:** View marks & term/cumulative results (SGPA/CGPA), download PDF report cards & hall tickets, browse/download model papers.

---

## Phase 5: Question Banks, Question Papers & Quizzes
- **Database:**
  - `0005_qbanks_quizzes.sql`: `question_banks`, `questions`, `question_papers`, `quizzes`, `quiz_questions`, `quiz_attempts`, `quiz_answers` + `question-papers` storage bucket + server-side auto-grading RPC.
- **Features:**
  - **Faculty / Admin:** Question bank management (topics, difficulty, MCQs/subjective), Normal Question Paper builder (sections, instructions, versioning, institutional header PDF export), Quiz builder (timer, randomization, attempt limits, instant vs delayed results, analytics).
  - **Student:** Available quizzes list, timed quiz runner with autosave & anti-accidental-exit guard, instant/delayed score & explanation review.

---

## Phase 6: OMR Scanning, Templates & Evaluation Pipeline
- **Infrastructure & Backend:**
  - Containerized Python FastAPI service (`services/omr-checker/`) wrapping MIT-licensed `OMRChecker` with `Dockerfile` for Google Cloud Run + automated pytest suite against sample sheet dataset (clean, skewed, low-light, rotated, partial erasures).
  - `0006_omr.sql`: `omr_templates`, `omr_exams`, `omr_scans`, `omr_results` + `omr-scans` bucket.
  - Edge Function `scan-omr` (auth, `omr_enabled` flag, signed URL, Cloud Run call, PIN-to-student matching, duplicate/ambiguity flagging).
- **Flutter & Features:**
  - Shared Dart OMR Geometry Schema generating both printable Vector PDFs (20/50/100 questions, 4/5 options, configurable PIN grid, Set A/B/C/D, corner markers) and canonical `template.json`.
  - Mobile Document Scanner UI (edge/marker guide, blur/glare/skew check, auto-capture, batch burst mode) + offline scan queue in Drift.
  - Web batch drag-and-drop uploader.
  - Verification & Review UI: Green matched cards, Red `"Student Not Found"` manual PIN/search assignment cards, Amber flagged cards (blank PIN digit, multi-mark, duplicate scan confirmation, uncertain bubble), per-question analytics, CSV export, atomic `"Push to Exam Marks"`.

---

## Phase 7: AI Exam Preparation, Certificates, Fees & Notifications
- **Database & Storage:**
  - `0007_ai_certs_fees_notifs.sql`: `certificate_templates`, `certificates`, `fee_structures`, `fee_payments`, `announcements`, `notifications`, `device_tokens`, `ai_usage` + `certificates` storage bucket.
- **Edge Functions:**
  - `ai-tutor` (Claude integration, `ai_enabled` + daily `ai_usage` quota, syllabus/model paper grounding, PII stripping, optional faculty quiz drafting).
  - `generate-certificate` & public `verify-certificate` (QR + serial verification).
  - `send-notification` (FCM push + in-app inbox via database webhooks).
- **Features:**
  - **Student:** AI Exam Prep workspace (topic explainer, syllabus mock tests, weak-topic analyzer, study planner, model paper summarizer with clear `"AI can make mistakes"` disclaimer), Certificates gallery & verification link sharing, Fee dues & payment receipts, Announcements & Notifications inbox (with category mute).
  - **College Admin:** Fee structure & manual payment recording + receipt PDF, Certificate templates, single/bulk issuing & revocation, College-wide announcements.
  - **Faculty:** Class announcements, AI quiz/paper drafting assistant (drafts always editable).

---

## Phase 8: Hardening, Performance, Accessibility & Release
- **Performance:** `EXPLAIN ANALYZE` audit on all hot queries, pagination audit (zero unbounded selects), Web bundle size optimization, image caching & compression.
- **Accessibility & Localization:** Contrast verification (4.5:1+), screen reader `Semantics` labels, web keyboard tab order & focus rings, complete `en` / `te` / `hi` ARB translations (or verified fallback).
- **Security & Operations:** OWASP mobile/web checklist, CSP headers for web, CORS lockdown, Sentry PII scrubbing verification, production PITR backup & restore drill.
- **Documentation & Store Prep:** `docs/OPERATIONS.md`, `docs/USER_GUIDES/` (per role), release checklist, store screenshots/assets, web deployment.

---

## Open Questions Requiring User Sign-Off Before Phase 1

All section 1.4 decisions have been documented in `docs/DECISIONS.md` with their recommended defaults. Before beginning **Phase 1** implementation, please confirm or adjust the following:

1. **Supabase Environments (`dev` / `staging` / `prod`):**  
   We currently have one connected Supabase project (`lccntisrpkyeeheduepi` — `CATALYST` in `ap-northeast-1`). Should we use `lccntisrpkyeeheduepi` as `dev` (or `prod`) and do you want to provision separate Supabase projects for `staging` and `prod` later, or use local Supabase CLI Docker for `dev`?
2. **Design System Brand Accent & College Branding:**  
   `docs/DESIGN_SYSTEM.md` proposes a neutral Graphite ramp with Catalyst Blue (`#3b82f6` dark / `#2563eb` light) as the default accent, overridable per college if desired. Confirm if you want a specific primary brand color for Catalyst.
3. **Question 1.4 Defaults Confirmation:**  
   Please confirm you are happy with the defaults recorded in `docs/DECISIONS.md`:
   - **D1:** 4 core roles + delegatable faculty permissions (`hod`, `exam_controller`, etc.)
   - **D2:** Student login via `College Code + PIN + Password` (synthetic email) with forced first-login password change
   - **D3/D4/D8:** Python FastAPI + MIT `OMRChecker` on Google Cloud Run + Catalyst-generated 20/50/100 question sheets
   - **D5:** Manual fee recording & receipts first (online gateway in a later update)
   - **D6:** Anthropic Claude via Supabase Edge Function
   - **D7:** English first with Telugu & Hindi ARB structure ready
   - **D9/D10:** Multi-tenant SaaS (`college_id` isolation), one college with multiple departments
