# Catalyst: Permissions Matrix & Row Level Security (RLS) Specification

Every table in `public` enforces `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` and `FORCE ROW LEVEL SECURITY`. Every non-`super_admin` policy enforces `NOT private.is_blocked_by_maintenance(school_id)`.

---

## 1. Trusted SQL Security Helpers (`private` schema, `SECURITY DEFINER STABLE`)

- `private.current_user_role() -> text`: Returns `profiles.role` for `auth.uid()` where `deleted_at IS NULL AND status = 'active'`.
- `private.current_user_school_id() -> uuid`: Returns `profiles.school_id` for `auth.uid()` (`NULL` for `super_admin`).
- `private.is_super_admin() -> bool`: `current_user_role() = 'super_admin'`.
- `private.is_school_admin(target_school_id uuid) -> bool`: `current_user_role() = 'school_admin' AND current_user_school_id() = target_school_id`.
- `private.is_same_school(target_school_id uuid) -> bool`: `target_school_id IS NOT NULL AND current_user_school_id() = target_school_id`.
- `private.has_faculty_permission(perm text) -> bool`: Checks active delegation flags (`is_hod`, `is_exam_controller`, `can_manage_timetables`, etc.) on `faculty_permissions` inside caller's school.
- `private.is_faculty_assigned_to_section(sec_id uuid, sub_id uuid DEFAULT NULL) -> bool`: Matches `teaching_assignments` for `current_user_faculty_id()` — covers BOTH home-school assignments and approved cross-school (`visiting_faculty`) assignments!
- `private.is_student_enrolled_cross_elective(sub_id uuid) -> bool`: True when `current_user_student_id()` holds an approved cross-school `course_registrations` row (`is_cross_school = true AND status = 'approved'`) for `sub_id`.
- `private.can_override_shared_policy(target_school_id uuid) -> bool`: True if `is_school_admin(target_school_id)` AND (`institution_settings.allow_school_policy_overrides = true` OR `schools.allow_policy_overrides = true`).
- `private.is_blocked_by_maintenance(target_school_id uuid DEFAULT NULL) -> bool`:
  1. `false` immediately if `is_super_admin()`.
  2. `true` if `auth.uid() IS NULL` or `current_user_role() IS NULL`.
  3. `true` if `institution_settings.maintenance_enabled = true`.
  4. For resolved `v_school_id := COALESCE(target_school_id, current_user_school_id())`: `true` if `schools.maintenance_enabled = true` OR `schools.status = 'suspended'`.

---

## 2. Role x Table x Action Permissions Matrix

**Legend:** `C` = Insert, `R` = Select, `U` = Update, `D` = Soft-Delete/Delete, `EF` = Edge Function Only (`service_role`), `O` = Allowed only if School Override is enabled, `CS` = Scoped solely to approved `cross_school_requests`, `-` = Denied.

| Table / Group | `super_admin` | `school_admin` (Own School) | `faculty` (Own School + `CS`) | `student` (Own Data + `CS`) |
| :--- | :--- | :--- | :--- | :--- |
| `institution` | `R, U` | `R` (public branding & name) | `R` | `R` |
| `institution_settings` | `R, U` | `R` (non-sensitive flags) | `R` (status) | `R` (status) |
| `schools` | `C(EF), R, U, D` | `R, U` (profile/timings of own school ONLY; cannot alter flags/limits/suspension) | `R` (own school + CS partner name) | `R` (own school + CS elective school name) |
| `profiles` | `R, U, EF(C)` | `R, U` (own school, non-role/non-school fields; `EF` for `C`) | `R` (own + school colleagues + assigned/`CS` students), `U` (own contact/avatar) | `R` (own), `U` (own password flag via RPC, avatar) |
| `admins` | `C(EF), R, U, D` | `R` (own school) | `-` | `-` |
| `faculty`, `faculty_permissions` | `R, U, D` | `C(EF for faculty), R, U, D` (own school) | `R` (own school directory & own perms) | `R` (minimal name/designation of teachers) |
| `students` | `R, U` | `C(EF), R, U, D` (own school) | `R` (own school / assigned + `CS` subject students), `U` (section transfer if permitted) | `R` (own row ONLY) |
| **Cross-School Coordination** (`cross_school_requests`) | `C, R, U` (approve/reject/execute any) | `C, R, U` (where `source_school_id` or `target_school_id` = own school; approve own side) | `R` (requests involving self) | `C, R` (own open-elective or transfer requests) |
| **Shared Policies** (`academic_years`, `terms`, `holidays`, `grading_schemes`, `certificate_templates`, `omr_templates`) | `C, R, U, D` (college-wide `school_id IS NULL` + any override) | `R` (college defaults) + `O` (`C, R, U, D` own `school_id`) | `R` (college defaults + own school overrides) | `R` (active years/terms/holidays/grading for own school) |
| **School Structure** (`departments`, `programs`, `classes`, `sections`, `subjects`, `rooms`, `program_subjects`, `syllabus_units`) | `C, R, U, D` (all) | `C, R, U, D` (own school) | `R` (own school + `CS` assigned subjects), `C, U` (`sections` if assigned/HOD) | `R` (own school classes/subjects + `CS` electives) |
| `teaching_assignments` | `C, R, U, D` (including `is_cross_school`) | `C, R, U, D` (own school intra-school ONLY) | `R` (own school + `CS` assignments) | `R` (own section assignments) |
| `class_enrollments`, `course_registrations` | `C, R, U, D` | `C, R, U, D` (own school) | `R` (assigned/`CS`), `U` (section transfer if permitted) | `R` (own history), `C` (elective registration in own school or via `cross_school_requests`) |
| `timetables`, `timetable_slots`, `timetable_substitutions`, `academic_calendar_events` | `C, R, U, D` | `C, R, U, D` (own school) | `R` (own slots across home + `CS` school), `C, U` if `can_manage_timetables` | `R` (own section + `CS` elective slots) |
| `attendance_sessions`, `attendance_records`, `attendance_summary`, `attendance_corrections` | `R, U, D` | `C, R, U, D` (own school) | `C, R, U` (assigned & `CS` subjects within edit window) | `R` (own rows/summary ONLY) |
| `leave_requests` | `R, U` | `R, U` (own school approvals) | `C, R` (own), `U` (approve student leave if permitted) | `C, R, U` (own pending only) |
| `exams`, `exam_subjects`, `exam_marks`, `results`, `result_subjects`, `hall_tickets`, `revaluation_requests` | `R, U` (can approve `pending_super_admin` publish gate & audit any) | `C, R, U, D` (own school; publish moves to `pending_super_admin` if gate ON, else `published`) | `C, R, U` (draft/submit marks on assigned/`CS` exam papers) | `R` (own hall tickets + published marks/results ONLY; `C` revaluation) |
| `question_banks`, `questions`, `question_papers`, `model_papers`, `quizzes`, `quiz_*` | `R` | `C, R, U, D` (own school) | `C, R, U, D` (assigned & `CS` subjects) | `R` (model papers & published quizzes for own classes/`CS` electives), `C, U` (own `quiz_attempts`/`quiz_answers`) |
| `omr_exams`, `omr_scan_batches`, `omr_scans`, `omr_results` | `R` | `C, R, U, D` (if `schools.omr_enabled`) | `C, R, U` (assigned/`CS` subjects if `omr_enabled`) | `R` (own `omr_results` when exam published) |
| **LMS & Services** (`assignments`, `study_materials`, `syllabus_progress`, `mentor_*`, `document_requests`, `helpdesk_tickets`, `feedback_*`, `exam_seating_allocations`, `invigilation_duties`, `backlog_registrations`, `admission_applications`) | `C, R, U, D` | `C, R, U, D` (own school) | `C, R, U` (LMS, syllabus, mentees, assigned invigilation/feedback) | `R` (published LMS/seating), `C, R, U` (own submissions/requests/backlogs/tickets) |
| `issued_certificates`, `student_documents`, `fee_structures`, `fee_allocations`, `fee_payments` | `R, U` | `C, R, U, D` (own school; verify/issue/record) | `R` (`student_documents` of assigned students) | `R` (own certs, docs, fees, payments), `C` (`fee_payments` online / `student_documents` upload) |
| **Campus Facilities Catalog** (`hostels`, `transport_routes`, `library_books`, `campus_clubs`, `placement_drives`, `scholarships`) | `C, R, U, D` (all college & school facilities) | `R` (college-wide `school_id IS NULL`) + `C, R, U, D` (own school entries) | `R` (read catalogs/routes/clubs) | `R` (active catalogs/routes/drives/scholarships) |
| **Campus Facility Allocations** (`hostel_allocations`, `hostel_gate_passes`, `hostel_feedback`, `transport_allocations`, `library_issues`, `event_registrations`, `placement_applications`, `scholarship_applications`) | `R, U` (all) | `C, R, U, D` (students in own school) | `R` (hostel passes/clubs they coordinate) | `C, R` (own applications, passes, feedback) |
| `announcements` | `C, R, U, D` (all scopes + college-wide `school_id IS NULL`) | `C, R, U, D` (own school / classes) | `C, R, U` (assigned / `CS` sections) | `R` (college-wide + own school + own section/`CS`) |
| `notifications`, `device_tokens` | `R, C, U, D` (own) | `R, U` (own) | `R, U` (own) | `R, U` (own) |
| `ai_study_sessions`, `import_jobs` | `R` (all) | `R` (`import_jobs` / AI metrics own school) | `R, C` (own `ai_study_sessions` if enabled) | `R, C` (own `ai_study_sessions` if `schools.ai_enabled`) |
| `audit_logs` | `R` (all college & schools) | `R` (own school ONLY) | `-` | `-` |

---

## 3. Anti-Escalation, Cross-School Guards & pgTAP Verification

1. **Immutable Role & School Binding (`prevent_profile_escalation` trigger):**
   - Any non-`service_role` and non-`super_admin` `UPDATE` on `profiles` attempting to change `role` or `school_id` raises `insufficient_privilege (42501)`.
   - Only `super_admin` or `service_role` RPCs (`transfer_student_school`) may change a user's `school_id`.
2. **Double-Booking Prevention Across Schools:**
   - Unique index on `timetables (term_id, faculty_id, day_of_week, slot_id) WHERE is_active = true` intentionally omits `school_id`, guaranteeing a visiting professor cannot be scheduled in two schools during the exact same bell slot.
3. **Append-Only Audit Log:**
   - `REVOKE UPDATE, DELETE ON public.audit_logs FROM anon, authenticated;` plus trigger blocking modification.
4. **pgTAP Policy Security Suite (`supabase/tests/rls_security.test.sql`):**
   - School A's `school_admin` CANNOT select, insert, update, or delete School B's students, faculty, marks, attendance, fees, or audit logs.
   - Faculty visiting School B CANNOT see School B's other subjects/students outside their approved `cross_school_requests` scope.
   - Student taking an open elective in School B CANNOT view other students or unrelated classes in School B.
   - Whole-college maintenance blocks ALL non-`super_admin` roles; single-school maintenance blocks only that school while School B continues operating.
   - Privilege escalation (`UPDATE profiles SET role = 'super_admin'`, modifying `school_id`) fails unconditionally.
