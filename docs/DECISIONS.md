# Catalyst: Architectural & Product Decisions (ADR)

This document records the authoritative product and architecture decisions for **Catalyst** following the transition to the **Single-College, Multi-School** hierarchy.

---

## Decision Log

### D1. Roles & Scoped Governance
- **Decision:** Four system roles mapped strictly to one fixed college:
  1. `super_admin`: Chairperson / Principal owning the entire fixed College (`institution`), all Schools, college-wide defaults, cross-school governance, and comparative dashboards.
  2. `school_admin` *(replaces `college_admin`)*: Dean / Head of a specific **School**, strictly bounded to their assigned `school_id` (`departments`, `programs`, `faculty`, `students`, exams, attendance, fees, certificates).
  3. `faculty`: Educator belonging to a school (`faculty.school_id`), with optional `faculty_permissions` (`is_hod`, `is_exam_controller`, `can_manage_timetables`, `can_approve_leave`) AND optional approved cross-school teaching assignments.
  4. `student`: Learner belonging to a school (`students.school_id`) with globally unique `pin_number`, plus optional cross-school open electives.

---

### D2. Student Authentication (PIN + Password Only)
- **Decision:** Remove `college_code` entirely. Students sign in with **PIN Number + Password only**, with the college's logo and colors loaded dynamically on the login screen.
- **Implementation:**
  - `students.pin_number` enforces college-wide uniqueness (`UNIQUE(pin_number)`).
  - `auth-login` looks up `students.pin_number` (case-insensitive) via `service_role` to resolve the user's hidden Auth email (supporting both legacy `@<old_code>.catalyst.app` accounts seamlessly during migration and new `@catalyst.internal` synthetic emails), verifying password cleanly without breaking existing logins.
  - First-time login enforces `/force-password-change`.

---

### D3. OMR Engine & Pipeline
- **Decision:** Containerized Python FastAPI + MIT-licensed `OMRChecker` on Google Cloud Run invoked exclusively via Supabase Edge Function (`omr-process`), checking `schools.omr_enabled` and matching scanned PINs across college/exam rosters cleanly. Instant OMR scan calculates scores even when a student PIN is unmatched so faculty can inspect/assign sheets effortlessly.

---

### D4. Standardized OMR Sheets & PDF Generation
- **Decision:** Single-source Dart geometry definitions generate printable 20, 50, and 100 question sheets (4/5 options, configurable PIN digits, Set A/B/C/D) alongside canonical `template.json` specifications.

---

### D5. Fee Management Scope
- **Decision:** School-scoped fee structures, student allocations, manual and simulated/recorded online fee payments with digitally formatted PDF receipts.

---

### D6. AI Exam Preparation
- **Decision:** Anthropic Claude invoked server-side from Edge Function `ai-exam-prep`, checking `schools.ai_enabled`, per-student daily usage limits, PII scrubbing, and clear academic disclaimer.

---

### D7. Localization
- **Decision:** English first via Flutter ARB scaffolding (`en`, `te`, `hi` stubs maintained).

---

### D8. Auxiliary Microservice Hosting
- **Decision:** Google Cloud Run serverless container for `OMRChecker`.

---

### D9. Institutional Hierarchy (Overrides Multi-College SaaS)
- **Decision:** **One Fixed College -> Multiple Schools -> Departments -> Programs -> Classes & Sections -> Subjects -> Faculty & Students**.
- **Consequences:** All SaaS multi-tenancy tables (`colleges`), `college_code`, SaaS plans (`trial/starter/growth/enterprise`), trial expiry checks, billing fields, and `create-college` flows are permanently retired. `institution` (`id = 1`) stores the single college's identity.

---

### D10. First-Time Bootstrap Model
- **Decision:** Public registration is disabled. A guarded one-time `bootstrap-super-admin` flow initializes the single `institution` record and first `super_admin` user when none exist.

---

### D11. Shared College Defaults & Controlled School Overrides
- **Decision:** `academic_years`, `terms`, `holidays`, `grading_schemes`, `certificate_templates`, and `omr_templates` are created at the college level (`school_id IS NULL`) by `super_admin` and inherited by all schools. Schools can create overrides (`school_id = current_user_school_id()`) **only** when `institution_settings.allow_school_policy_overrides = true` (or school override flag enabled).

---

### D12. Cross-School Coordination & Result Publishing Gate
- **Decision:** Student transfers across schools, visiting cross-school faculty, and cross-school open electives go through `cross_school_requests`, approved via Super Admin or dual School Admins, and recorded in `audit_logs`. An optional `institution_settings.require_super_admin_result_approval` switch lets the Chairperson/Principal hold final sign-off before school exam results publish.
