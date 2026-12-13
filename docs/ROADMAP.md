# Catalyst: Single-College Multi-School Migration Roadmap & Impact Inventory

This roadmap tracks the architectural refactor transitioning Catalyst from **Multi-College SaaS** (`colleges` / `college_id` / `college_admin`) to **Single Fixed College -> Multiple Schools** (`institution` / `schools` / `school_id` / `school_admin`), plus complete audit of every affected specification item, database object, Edge Function, and Flutter screen.

---

## 1. Comprehensive Impact Inventory (Everything Affected in Earlier Prompts & Repo)

### A. Prompt / Spec Sections Replaced or Modified
1. **Multi-Tenancy & Isolation -> School-Scoped Partitioning inside One Fixed College:**
   - Replace `colleges` & `college_settings` with singleton `institution` + `institution_settings` (`id = 1`) and `schools`.
   - Rename `college_id` -> `school_id` across ~95 tenant tables, indexes, constraints, RPCs, views, triggers, and Storage paths.
   - Delete SaaS concepts: `college_code`, `create-college`, plans (`trial/starter/growth/enterprise`), `trial_ends_at`, `subscription_ends_at`, billing status `expired`, and multi-tenant onboarding.
2. **Roles & Naming:**
   - `super_admin`: becomes Chairperson / Principal of the fixed college (manages institution branding, shared calendars/grading/templates, schools, school admins, cross-school approvals, optional exam publish approval, comparative all-school analytics).
   - `college_admin` -> `school_admin`: becomes Dean / HOD-level head of a single School.
   - `faculty` & `student`: belong to a home `school_id` (+ bounded cross-school access via `cross_school_requests`).
3. **Authentication & Login UX:**
   - Student Login drops `College Code` completely -> **PIN + Password only** (`UNIQUE(pin_number)` college-wide).
   - Login screen displays the single fixed college's logo, name, and theme colors from `institution`.
   - Add one-time Super Admin Bootstrap (`/bootstrap` + `bootstrap-super-admin` Edge Function).
4. **Shared Policies vs School Ownership:**
   - `academic_years`, `terms`, `holidays`, `grading_schemes`, `certificate_templates`, `omr_templates` allow `school_id IS NULL` (college defaults) with optional per-school overrides when enabled by Super Admin.
   - Campus-wide facilities (`hostels`, `transport_routes`, `library_books`, `campus_clubs`, `placement_drives`, `scholarships`) support shared college catalog rows (`school_id IS NULL`) while allocations remain tracked by `school_id`.
5. **Cross-School Coordination (New):**
   - `cross_school_requests` table + RPCs + UI for **Student Transfers between Schools**, **Visiting Faculty across Schools**, and **Open Electives across Schools**, plus global cross-school faculty timetable clash uniqueness (`(term_id, faculty_id, day_of_week, slot_id)`).
   - Optional Super Admin final approval step inside `publish_exam` (`pending_super_admin`).
6. **Maintenance Mode & Support Impersonation:**
   - Maintenance scopes become **Whole College** (`institution_settings`) or **Single School** (`schools`).
   - Impersonation becomes **View as School Admin** (`impersonate-school`, inspecting one `school_id`).

### B. Supabase Live Database & Edge Functions Impact (`lccntisrpkyeeheduepi`)
- **Migrations (`supabase/migrations/0013_single_college_schools.sql`+):**
  - Migrate existing `public.colleges` (`GODAVARI GLOBAL UNIVERSITY`) into `public.institution` + initial `public.schools` row (preserving existing faculty/students/exams cleanly).
  - Update `profiles.role` check & migrate `'college_admin'` -> `'school_admin'`; rename `college_id` -> `school_id` across all tables & indexes & foreign keys.
  - Drop unused SaaS plan/billing columns & old `college_settings`/`colleges` table cleanly (or transition via additive migration with zero data loss).
  - Rewrite all `private.*` helpers, ~95 table RLS policies, Storage bucket policies, triggers, views, and ~35 Postgres RPCs around `school_id`, `school_admin`, shared defaults, and `cross_school_requests`.
  - Update `supabase/tests/rls_security.test.sql` (School A vs School B isolation, cross-school bounded scopes, student lateral isolation, maintenance lock).
- **Edge Functions (14 functions):**
  - Replace `create-college` -> `create-school`, `impersonate-college` -> `impersonate-school`, `export-college-data` -> `export-school-data`.
  - Add `bootstrap-super-admin`.
  - Update `boot-status`, `auth-login`, `provision-user`, `bulk-import-users`, `reset-user-password`, `omr-process`, `ai-exam-prep`, `fee-receipt-generate`, `verify-certificate`, `process-events`, and `_shared/edge_utils.ts`.

### C. Flutter Codebase Impact (`lib/`)
- ~1,619 symbol/string references (`college_id` -> `school_id`, `college_admin` -> `school_admin`, `colleges` -> `schools`, `collegeCode` removed):
  - `lib/features/auth/`: Remove college code from `dedicated_auth_screen.dart` & `login_screen.dart`; render college branding from `institution`; add `/bootstrap` first-time setup UI.
  - `lib/features/super_admin/`: Rename `SuperAdminCollegesScreen` -> `SuperAdminSchoolsScreen` (remove plans/billing, add school limits & override switches), rebuild `SuperAdminDashboardScreen` to compare **all schools side-by-side**, add **Institution Settings & Shared Policies** (years/terms/holidays/grading/templates + `require_super_admin_result_approval`), add **Cross-School Requests & Result Sign-Off** console, update Maintenance screen to Whole College vs Single School.
  - `lib/features/school_admin/` *(renamed/migrated from `college_admin`)*: `/school-admin/*` routes, School Setup Wizard (without duplicating college-wide settings unless overrides enabled), cross-school request initiation/approval inside school.
  - `lib/features/faculty/`, `lib/features/student/`, `lib/features/ecosystem/`, `lib/features/shared/`, `lib/features/operations/`, `lib/features/exams/`: Update providers (`schoolIdProvider`, `institutionProvider`), repositories, OMR matching, cross-school open electives/visiting teaching display, and FinScope `CleanCard` UI consistency.

---

## 2. Execution Phases (Upon Spec Approval)

1. **Phase S1 — Database Migration via Supabase MCP (`0013+`):**
   Create `institution`, `institution_settings`, `schools`, `cross_school_requests`; migrate live GGU data safely; rename `college_id` -> `school_id` and `college_admin` -> `school_admin`; enable nullable shared defaults (`academic_years`, `terms`, `holidays`, `grading_schemes`, `certificate_templates`, `omr_templates`); rebuild all RLS helper functions, policies, storage policies, and RPCs; pass pgTAP policy matrix.
2. **Phase S2 — Edge Functions Redeploy via Supabase MCP:**
   Deploy `bootstrap-super-admin`, `create-school`, `impersonate-school`, `export-school-data`, updated `boot-status`, `auth-login` (PIN-only), `provision-user`, `bulk-import-users`, `reset-user-password`, `omr-process`, `ai-exam-prep`, `fee-receipt-generate`, `verify-certificate`, `process-events`.
3. **Phase S3 — Flutter Auth, Super Admin & School Admin Refactor:**
   Update auth models/controllers/routing (`/school-admin/*`, `/bootstrap`, PIN-only login with institution branding), Super Admin side-by-side schools dashboard + Schools CRUD + Institution/Shared Policy manager + Cross-School approvals, and School Admin portal.
4. **Phase S4 — Faculty, Student & Ecosystem Alignment:**
   Update remaining repositories/screens (`faculty`, `student`, `exams`, `operations`, `ecosystem`, `shared`) to use `school_id` + cross-school assignments/open electives, keeping FinScope `CleanCard` layout 100% consistent.
5. **Phase S5 — Verification:**
   Run `flutter analyze --fatal-infos`, `flutter test --reporter expanded` (updated auth/UI/router tests), pgTAP database isolation verification, and `flutter build web --release`.
