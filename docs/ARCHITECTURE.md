# Catalyst: System Architecture Specification

Catalyst is a multi-tenant, production-grade College Management System engineered for **Android**, **iOS**, and **Web** (Chrome, Safari, Edge) using **Flutter** and **Supabase** (Postgres 17, GoTrue Auth, Storage, Realtime, Edge Functions), supplemented by a containerized **Python FastAPI + OpenCV** microservice on **Google Cloud Run** for OMR processing and **Anthropic Claude** for syllabus-grounded AI exam preparation.

---

## 1. High-Level System Topology

```mermaid
flowchart TB
    subgraph Clients["Client Layer (Flutter 3.x - Android, iOS, Web)"]
        UI["Adaptive UI (catalyst_ui / unslop tokens)"]
        State["Riverpod (Code-gen Providers)"]
        Router["go_router (Role + Maintenance + Password Guards)"]
        LocalDB["Drift (SQLite) Offline Queue & Cache"]
        Cam["Mobile OMR Scanner / Web Batch Uploader"]
    end

    subgraph Supabase["Supabase Platform (Project: lccntisrpkyeeheduepi)"]
        Auth["Supabase Auth (Email/Pass + Synthetic PIN Email)"]
        PG["Postgres 17 (Shared Schema + Strict RLS + Audit Triggers)"]
        RT["Realtime (Maintenance Broadcast, Notifications, OMR Job Status)"]
        Store["Private Storage Buckets ({college_id}/{entity}/{id}/{file})"]
        Edge["Edge Functions (Deno / TypeScript)"]
    end

    subgraph External["External Managed Services"]
        CloudRun["Google Cloud Run (Python FastAPI + OMRChecker)"]
        Claude["Anthropic Claude API (AI Tutor & Question Drafting)"]
        FCM["Firebase Cloud Messaging (Push Notifications)"]
        Sentry["Sentry (Crash & Performance Telemetry)"]
    end

    Clients <-->|"HTTPS / WSS (Anon Key + User JWT)"| Supabase
    Clients -->|"Crash Reports"| Sentry
    Edge -->|"Signed URL + Template JSON"| CloudRun
    Edge -->|"Sanitized Academic Context"| Claude
    Edge -->|"Device Token Push"| FCM
```

---

## 2. Multi-Tenancy & Isolation Architecture

Catalyst uses a **Single Database, Shared Schema** SaaS model:

1. **Tenant Partitioning:** Every tenant-owned table carries `college_id uuid not null references colleges(id)` and a composite index leading with `college_id` (e.g., `(college_id, ...)`).
2. **Trusted Claim Resolution:** RLS policies never trust `college_id` sent in request bodies or query parameters. Instead, helper SQL functions (`current_user_college_id()`, `current_user_role()`, `is_super_admin()`) derive the caller's identity strictly from `auth.uid()` joined against `public.profiles` (marked `SECURITY DEFINER STABLE` with `search_path = public`).
3. **Database-Enforced Maintenance Mode:**
   - Global state lives in `platform_settings`; per-college state lives in `college_settings`.
   - `is_blocked_by_maintenance(target_college_id uuid)` evaluates inside every non-super-admin RLS policy (`USING` and `WITH CHECK`). Even if an outdated client or direct API caller bypasses the UI, Postgres rejects reads and writes while maintenance is active.
   - Flutter subscribes to Postgres Changes via Supabase Realtime on `platform_settings` and the user's `college_settings` row to immediately display a full-screen maintenance lock screen with countdown and message.
4. **Feature Flags & Quotas:**
   - `college_settings` stores `omr_enabled`, `ai_enabled`, `quizzes_enabled`, `fees_enabled`, `certificates_enabled`, `max_students`, `max_faculty`, `storage_quota_mb`, `plan`, `trial_ends_at`, and `status` (`active`, `suspended`, `expired`).
   - Triggers and Edge Functions enforce hard limits (e.g., blocking student/faculty creation when active count reaches `max_students`/`max_faculty` or rejecting uploads above `storage_quota_mb`).

---

## 3. Identity & Authentication Architecture

### 3.1 Dual Login Flows
1. **Staff Login (Super Admin, College Admin, Faculty):**
   - Standard Email + Password via `supabase.auth.signInWithPassword`.
   - Password reset via Supabase Auth email recovery link.
2. **Student PIN Login:**
   - UI captures `College Code` + `PIN` + `Password`.
   - Client normalizes inputs (`trim`, lowercase college code, uppercase/normalized PIN) and maps to synthetic email: `{pin}@{college_code}.catalyst.app`.
   - Note: Synthetic emails have email confirmation auto-verified server-side by the provisioning Edge Function; students never need a real inbox to sign in.
   - Password reset for students is initiated by an Admin or authorized Faculty member via Edge Function, generating a one-time temporary password and setting `must_change_password = true`.

### 3.2 Provisioning & Security Controls
- **Zero Client-Side Service Role:** All user creation (`super_admin` creating `college_admin`, `college_admin` creating `faculty` or `students`, and CSV/Excel bulk imports) runs strictly inside Edge Functions (`provision-user`, `bulk-import-users`) using `SUPABASE_SERVICE_ROLE_KEY`.
- **First-Login Password Change:** `profiles.must_change_password = true` forces `go_router` to lock navigation to `/force-password-change` until updated via `supabase.auth.updateUser` and cleared via a dedicated Edge Function / RPC that cannot be spoofed to alter `role` or `college_id`.
- **Rate Limiting & Session Hygiene:**
  - `auth_attempts` table / Edge Function login proxy tracks failed attempts per IP and identifier, locking temporarily after repeated failures.
  - Configurable idle session timeout in Flutter lifecycle observer + Supabase JWT expiry.
- **Support Impersonation:** Super Admin can enter read-only "View as College Admin" mode via an audited Edge Function (`impersonate-college`) that logs an `audit_logs` entry before issuing a scoped, read-only session context banner.

---

## 4. Flutter Application Architecture

Catalyst follows a **Feature-First Clean Architecture** combined with a shared internal UI package:

```text
lib/
├── main_dev.dart / main_staging.dart / main_prod.dart
├── app/
│   ├── app.dart                  # MaterialApp.router, Theme, Localization, Maintenance Listener
│   ├── flavors.dart              # Environment config (Supabase URL/Anon Key, Sentry DSN, Min Version)
│   └── router/
│       ├── app_router.dart       # go_router with role guards, maintenance guard, password guard
│       └── routes.dart           # Typed route constants per role
├── core/
│   ├── ui/                       # catalyst_ui widget library (unslop-based design tokens & components)
│   ├── network/                  # Supabase client provider, Edge Function callers, retry wrappers
│   ├── offline/                  # Drift SQLite database, sync engine, conflict resolution rules
│   ├── error/                    # Sentry integration, typed Failure hierarchy
│   └── l10n/                     # ARB files (app_en.arb, app_te.arb, app_hi.arb)
└── features/
    ├── auth/                     # Login (Staff & PIN), force password change, reset, consent/privacy
    ├── super_admin/              # Platform dashboard, colleges, plans/flags, maintenance, audit, min-version
    ├── college_admin/            # Setup wizard, people, academic structure, timetable, reports, fees
    ├── faculty/                  # Today view, attendance, marks entry, quizzes, question papers, OMR scan
    ├── student/                  # Home, attendance, results, model papers, quizzes, AI tutor, certificates
    └── shared/                   # Notifications inbox, leave requests, announcements, profile
```

### 4.1 State Management & Data Modeling
- **Riverpod (`riverpod_annotation` + `riverpod_generator`):** AsyncNotifier / StreamProvider controllers per feature; repository layer abstracts Supabase PostgREST + Drift local cache.
- **Freezed + JsonSerializable:** Immutable DTOs and domain models with strict null-safety and `fromJson`/`toJson`.
- **go_router:** Declarative navigation with reactive `refreshListenable` bound to `authState`, `profile`, `maintenanceMode`, and `minAppVersion`.

### 4.2 Adaptive Navigation Shell
- **Phone (`< 600px`):** `NavigationBar` (bottom bar, 4-5 primary destinations per role) + `Drawer` or "More" sheet for secondary modules.
- **Tablet (`600px–1024px`):** `NavigationRail` + master-detail split where appropriate.
- **Desktop (`> 1024px`):** Persistent 250px `Sidebar` (Deepest Surface `#0f0f10` dark / `#fafafa` light) + breadcrumb header + multi-column content grid capped at `1440px`–`1600px`.

---

## 5. Offline Queue & Synchronization (Drift SQLite)

Offline-first support is scoped deliberately to high-frequency field operations where classroom Wi-Fi/cellular signals drop:

1. **Attendance Marking Queue (`offline_attendance_queue`):**
   - Faculty downloads today's assigned classes & student rosters on login/refresh into Drift.
   - Marking attendance writes immediately to Drift with a client-generated `idempotency_key` (UUID v4) and `captured_at` timestamp.
   - **Conflict Resolution Rule:** Last-write-wins *within* the college's editable window if the session is unlocked; if an admin already locked or edited the session server-side (`locked_at IS NOT NULL`), the sync worker marks the queued item as `conflict_needs_review` and notifies the faculty member rather than overwriting locked records.
2. **OMR Scan Queue (`offline_omr_queue`):**
   - Captured sheet images are saved to local app storage and queued in Drift with `exam_id` and checksum.
   - Background sync worker uploads images sequentially to `omr-scans` bucket and invokes `scan-omr` once connectivity resumes.

---

## 6. Backend Services & Edge Functions

| Edge Function | Caller Role | Purpose |
| :--- | :--- | :--- |
| `provision-user` | `super_admin`, `college_admin` | Creates auth user (staff email or student synthetic PIN email) + `profiles` + role table row (`admins`/`faculty`/`students`) enforcing `max_students`/`max_faculty`. |
| `bulk-import-users` | `college_admin` | Parses validated CSV/Excel batch, creates users transactionally or per-row, records `import_jobs`, returns per-row success/error report. |
| `reset-user-password` | `super_admin`, `college_admin`, `faculty` (if permitted) | Resets password for student/faculty within same college, sets `must_change_password = true`, logs audit event. |
| `scan-omr` | `faculty`, `college_admin` | Validates `omr_enabled`, issues signed URL for `omr-scans`, calls Cloud Run OMRChecker service, matches PIN to class roster, persists `omr_scans`/`omr_results`. |
| `ai-tutor` | `student`, `faculty` (drafting) | Validates `ai_enabled`, checks daily `ai_usage` quota, loads syllabus + model paper context, strips PII, calls Claude API, logs usage. |
| `generate-certificate` | `college_admin` | Renders certificate PDF with unique `serial` + `qr_token`, uploads to private bucket, records `certificates`. |
| `verify-certificate` | Public (Anon) | Read-only verification endpoint accepting `serial` or `qr_token` returning minimal non-sensitive verification status (valid/revoked, student name, college, issued date). |
| `send-notification` | Internal DB Webhook / Trigger | Dispatches FCM push notifications to `device_tokens` and inserts `notifications` inbox rows respecting mute preferences. |
| `impersonate-college` | `super_admin` | Starts time-bounded read-only support view session for a target college; writes mandatory `audit_logs` record. |

---

## 7. Environments, CI/CD & Observability

- **3 Environments:** `dev`, `staging`, `prod` mapped to separate Supabase projects and Flutter entrypoints/flavors (`--flavor dev/staging/prod` for Android/iOS, `--dart-define-from-file` for Web).
- **CI/CD (GitHub Actions):**
  1. `flutter analyze --fatal-infos` (zero warnings/errors).
  2. `flutter test` (unit + widget tests).
  3. Supabase migration check & pgTAP RLS security tests against ephemeral local Supabase / staging.
  4. Build Web (`flutter build web --release`) + Android APK/AAB (`flutter build apk --release`).
  5. Dependency vulnerability audit (`dart pub outdated` / GitHub Dependabot).
- **Observability:**
  - **Sentry:** Captures unhandled Flutter errors, Edge Function exceptions, and Cloud Run FastAPI traces with PII scrubbing enabled.
  - **Version Gate:** `platform_settings.min_app_version` checked on app startup; blocks outdated builds with a mandatory update prompt.
  - **Backups & PITR:** Supabase Point-in-Time Recovery enabled in production; documented restore verification runbook in `docs/OPERATIONS.md` (Phase 9).
