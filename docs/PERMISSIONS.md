# Catalyst: Permissions Matrix & Row Level Security (RLS) Specification

Every table in Catalyst enables `ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`. No table is accessible without an explicit policy. Furthermore, every non-super-admin policy enforces `NOT public.is_blocked_by_maintenance(college_id)` at the database level.

---

## 1. Security Helper Functions (`SECURITY DEFINER`, `search_path = public`)

To prevent RLS recursion and client-spoofing, policies use trusted SQL helpers anchored solely to `auth.uid()`:

- `current_user_role() -> text`: Returns `profiles.role` for `auth.uid()` where `deleted_at IS NULL AND status = 'active'`.
- `current_user_college_id() -> uuid`: Returns `profiles.college_id` for `auth.uid()`.
- `is_super_admin() -> bool`: `current_user_role() = 'super_admin'`.
- `is_college_admin(target_college_id uuid) -> bool`: `current_user_role() = 'college_admin' AND current_user_college_id() = target_college_id`.
- `has_faculty_permission(perm text, dept_id uuid DEFAULT NULL) -> bool`: Checks `faculty_permissions` for `auth.uid()`.
- `is_faculty_assigned_to_class(target_class_id uuid, target_subject_id uuid DEFAULT NULL) -> bool`: Checks `teaching_assignments` for `auth.uid()`.
- `is_blocked_by_maintenance(target_college_id uuid DEFAULT NULL) -> bool`:
  - Returns `false` if `is_super_admin()`.
  - Returns `true` if `platform_settings.maintenance_enabled = true`.
  - Returns `true` if `college_settings.maintenance_enabled = true` or `college_settings.status IN ('suspended', 'expired')` for `target_college_id` (or `current_user_college_id()`).

---

## 2. Role x Table x Action Permissions Matrix

**Legend:** `C` = Create (INSERT), `R` = Read (SELECT), `U` = Update, `D` = Delete/Soft-Delete, `EF` = Edge Function Only (Service Role), `-` = Denied.

| Table | `super_admin` | `college_admin` (Own College) | `faculty` (Own College) | `student` (Own College) |
| :--- | :--- | :--- | :--- | :--- |
| `platform_settings` | `R, U` | `R` (Public status/min_version) | `R` (Public status/min_version) | `R` (Public status/min_version) |
| `colleges` | `C, R, U, D` | `R, U` (branding/academic prefs only) | `R` | `R` |
| `college_settings` | `C, R, U` | `R` (own) | `R` (own) | `R` (own) |
| `profiles` | `R, U (EF for C)` | `R, U` (own college, non-role fields; `EF` for `C`) | `R` (own + assigned students/colleagues), `U` (own name/avatar) | `R` (own), `U` (own password flag via EF/RPC, avatar) |
| `admins` | `C(EF), R, U, D` | `R` (own) | `-` | `-` |
| `faculty` | `R` | `C(EF), R, U, D` | `R` (own college directory) | `R` (minimal name/dept of own teachers) |
| `faculty_permissions` | `R` | `C, R, U, D` | `R` (own permissions) | `-` |
| `students` | `R` | `C(EF), R, U, D` | `R` (assigned classes), `U` (section move if permitted) | `R` (own row ONLY) |
| `academic_years`, `terms` | `R` | `C, R, U, D` | `R` | `R` |
| `departments`, `programs`, `rooms` | `R` | `C, R, U, D` | `R` | `R` |
| `classes` | `R` | `C, R, U, D` | `R` | `R` (own/enrolled classes) |
| `sections` | `R` | `C, R, U, D` | `C, R, U` (assigned classes) | `R` (own class sections) |
| `subjects` | `R` | `C, R, U, D` | `R` | `R` (enrolled class subjects) |
| `teaching_assignments` | `R` | `C, R, U, D` | `R` (own assignments) | `R` (own class assignments) |
| `class_enrollments` | `R` | `C, R, U, D` | `R` (assigned classes), `U` (section transfer; class transfer if permitted) | `R` (own enrollment history) |
| `timetable_slots` | `R` | `C, R, U, D` | `R` (own + class slots; `C,U` if `manage_timetable`) | `R` (own class published slots) |
| `holidays`, `academic_calendar_events` | `R` | `C, R, U, D` | `R` | `R` |
| `attendance_sessions` | `R` | `C, R, U, D` | `C, R, U` (assigned class/subject; `U` blocked after `locked_at` or edit window) | `R` (sessions for own class) |
| `attendance_records` | `R` | `C, R, U, D` (edits audited) | `C, R, U` (for unlocked sessions within edit window) | `R` (own rows ONLY) |
| `leave_requests` | `R` | `R, U` (approve/reject any) | `C, R` (own), `U` (approve student leave if permitted/assigned) | `C, R, U` (own pending only) |
| `grading_schemes` | `R` | `C, R, U, D` | `R` | `R` |
| `exams` | `R` | `C, R, U, D` (validate & publish) | `C, R, U` (own assigned classes/subjects; `U` blocked once published) | `R` (scheduled/published for own class) |
| `exam_marks` | `R` | `C, R, U, D` (validate; post-publish edits require reason & audit) | `C, R, U` (assigned exams before publish/lock) | `R` (own rows ONLY, after `exams.status = 'published'`) |
| `results`, `hall_tickets` | `R` | `C, R, U` | `R` (assigned classes) | `R` (own rows ONLY, when published) |
| `question_banks`, `questions` | `R` | `C, R, U, D` | `C, R, U, D` (for assigned subjects) | `-` |
| `question_papers` | `R` | `C, R, U, D` | `C, R, U, D` (for assigned subjects) | `-` |
| `model_papers` | `R` | `C, R, U, D` | `C, R, U, D` (assigned subjects) | `R` (own class & `visibility = 'students'`) |
| `quizzes`, `quiz_questions` | `R` | `C, R, U, D` | `C, R, U, D` (assigned classes/subjects) | `R` (published quizzes for own class) |
| `quiz_attempts`, `quiz_answers` | `R` | `R` | `R` (assigned classes) | `C, R, U` (own active attempts ONLY) |
| `omr_templates` | `C, R, U, D` (global) | `C, R, U, D` (own college) + `R` (global) | `R` (own college + global) | `-` |
| `omr_exams`, `omr_scans`, `omr_results` | `R` | `C, R, U, D` | `C, R, U` (assigned exams; requires `omr_enabled`) | `R` (own `omr_results` once exam published) |
| `certificate_templates` | `C, R, U, D` (global) | `C, R, U, D` (own college) + `R` (global) | `-` | `-` |
| `certificates` | `R` | `C(EF), R, U` (issue/revoke) | `-` | `R` (own issued certificates; public verify via EF) |
| `fee_structures` | `R` | `C, R, U, D` | `-` | `R` (applicable to own program/class) |
| `fee_payments` | `R` | `C, R, U` | `-` | `R` (own payment history) |
| `student_documents` | `R` | `C, R, U, D` | `R` (assigned students) | `R` (own documents) |
| `announcements` | `C, R, U, D` (platform) | `C, R, U, D` (college/class) | `C, R, U, D` (assigned class/section) | `R` (platform + own college + own class/section) |
| `notifications` | `R` (own) | `R, U` (own `is_read`) | `R, U` (own `is_read`) | `R, U` (own `is_read`) |
| `device_tokens` | `C, R, U, D` (own) | `C, R, U, D` (own) | `C, R, U, D` (own) | `C, R, U, D` (own) |
| `ai_usage` | `R` | `R` (college aggregate) | `R` (own) | `R` (own; `C/U` via EF only) |
| `import_jobs` | `R` | `C(EF), R` | `-` | `-` |
| `audit_logs` | `R` (all) | `R` (own college ONLY) | `-` | `-` |

---

## 3. Anti-Escalation & Integrity Guards

1. **Immutable Role & College Binding:**  
   A `BEFORE UPDATE` trigger on `profiles` raises an exception (`insufficient_privilege`) if any non-`service_role` caller attempts to modify `profiles.role` or `profiles.college_id`, or if a user tries to update another user's `must_change_password` or `status`.
2. **Append-Only Audit Trail:**  
   `REVOKE UPDATE, DELETE ON public.audit_logs FROM anon, authenticated;` plus an explicit trigger blocking `UPDATE`/`DELETE` even for superuser mistakes in application logic.
3. **Storage Bucket Policies:**  
   Every storage object upload and download verifies:
   - `(storage.foldername(name))[1] = current_user_college_id()::text`
   - `NOT is_blocked_by_maintenance(current_user_college_id())`
   - Role ownership for sensitive buckets (`omr-scans` writable only by faculty/admin; `certificates` writable only by `service_role`; `student-documents` readable only by admin/assigned faculty/owning student).
4. **pgTAP Verification Suite (`supabase/tests/rls_security.test.sql`):**  
   Every phase runs automated pgTAP tests proving:
   - Cross-tenant isolation (College A user cannot SELECT/INSERT/UPDATE/DELETE College B rows).
   - Student lateral isolation (Student 1 cannot read Student 2's marks, attendance, fees, or documents).
   - Faculty scope isolation (Faculty X cannot mark attendance or enter marks for unassigned Class Y).
   - Maintenance mode lock (non-super-admin operations fail immediately when global or college maintenance is enabled).
   - Role escalation denial (`UPDATE profiles SET role = 'super_admin'` fails).
