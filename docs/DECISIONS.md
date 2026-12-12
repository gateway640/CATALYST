# Catalyst: Architectural & Product Decisions (ADR)

This document records the foundational product and technical decisions for **Catalyst**, including default options adopted per section 1.4 of the Master Specification. Any changes to these defaults require explicit sign-off.

---

## Decision Log

### D1. User Roles & Permission Delegation
- **Decision:** Four primary system roles:
  1. `super_admin` (Platform Operator)
  2. `college_admin` (Institution Administrator)
  3. `faculty` (Educator / Staff)
  4. `student` (Enrolled Learner)
- **Delegation Model:** A College Admin can grant custom operational capabilities / designations to faculty members (e.g., Head of Department [HOD], Exam Controller, Academic Coordinator). These permissions are stored in a `faculty_permissions` / `department_heads` join table and checked dynamically via Supabase RLS policies and Edge Functions.
- **Consequences:** Keeps core identity and authentication clean (4 fixed roles in `profiles.role`) while providing flexibility for institutional hierarchy without rigid role explosion.

---

### D2. Student PIN Authentication Mechanism
- **Decision:** Students log in via **College Code + Student PIN + Password**.
- **Implementation:**
  - Supabase Auth requires an email address. Catalyst maps student credentials to a deterministic synthetic email format:  
    `{pin}@{college_code}.catalyst.app` (e.g., `21CS101@aec.catalyst.app`).
  - Synthetic accounts are provisioned exclusively via backend Supabase Edge Functions using the service-role key.
  - Initial provisioning sets a temporary password and flags `must_change_password = true`.
  - On first login, the mobile/web client intercepts the session and forces a new password creation before granting access to dashboard routes.
  - Password reset flows: Staff use email recovery; students use admin/faculty-assisted reset or secret token approved by College Admin. Phone OTP authentication is earmarked as a Phase 8 enhancement.

---

### D3. OMR Engine & Scanning Pipeline Architecture
- **Decision:** Hybrid Cloud-assisted Architecture.
  - **Capture:** Mobile devices utilize a custom Flutter camera document scanner (with OpenCV/MLKit live boundary quad detection, skew analysis, auto-capture on stabilization, and batch burst scanning). Web clients utilize high-resolution multi-file drag-and-drop / file picker.
  - **Processing Engine:** A lightweight, containerized Python (FastAPI + OpenCV + NumPy) microservice wrapping `OMRChecker` deployed to **Google Cloud Run**.
  - **Invocation:** The Flutter client uploads scans to a private Supabase Storage bucket (`omr-scans`), then invokes a secure Supabase Edge Function (`scan-omr`). The Edge Function validates tenant limits, calls the Cloud Run service with a signed URL, matches the detected PIN against the student roster, logs the audit event, and returns structured marks/confidence JSON.
- **License Compliance:** The `OMRChecker` repository is confirmed licensed under the **MIT License** (Copyright 2024-present Udayraj Deshmukh). It is safe for closed-source commercial SaaS deployment without copyleft GPL obligations.

---

### D4. OMR Sheet Standardization & Generator
- **Decision:** Standardized Catalyst-owned OMR sheets generated dynamically from vector templates.
- **Layouts Supported:**
  1. **20 Questions** (4 or 5 options, 4-digit or 6-digit PIN grid, Sets A/B/C/D)
  2. **50 Questions** (4 or 5 options, 6-digit to 10-digit PIN grid, Sets A/B/C/D)
  3. **100 Questions** (4 or 5 options, 8-digit to 10-digit PIN grid, Sets A/B/C/D)
- **Coupling Guarantee:** The Flutter/PDF generator generates the printable vector PDF and the exact `template.json` specification from a single source of truth (Dart schema definition), preventing dimensional drift between printed paper and computer vision coordinates.

---

### D5. Fee Management Scope
- **Decision:** Fee Structure Definition, Invoicing, and Manual Payment Recording with Receipt Generation (Phase 1-4).
  - Admins can create fee categories, assign fee heads to programs/classes, generate dues, record manual bank transfer/cash/cheque payments, and issue digitally signed PDF receipts.
  - Payment Gateway integration (Razorpay / Stripe) is designed as a modular plug-in scheduled for Phase 8.

---

### D6. AI Provider & Architecture
- **Decision:** **Anthropic Claude 3.5 Sonnet / Claude 3.5 Haiku** (via Supabase Edge Functions).
  - API keys reside solely in Supabase Vault / Edge Function secrets.
  - Client sends prompts to Edge Function `ai-tutor`.
  - Edge Function enforces college-level `ai_enabled` feature flags, checks daily token/request quotas per student in `ai_usage`, validates academic context (student's enrolled syllabus + approved model papers), and applies safety prompts.

---

### D7. Internationalization (i18n) & Localization
- **Decision:** English-first with strict Flutter ARB architecture (`intl` and `flutter_localizations`).
  - No hardcoded strings anywhere in UI.
  - Localization infrastructure prepared from Day 1 with language selectors for English (`en`), Telugu (`te`), and Hindi (`hi`).

---

### D8. Hosting Infrastructure for Auxiliary Microservices
- **Decision:** **Google Cloud Run** (Serverless Containers).
  - Hosts the Python FastAPI OMR service.
  - Zero idle cost (scale to zero instances when no scans are active).
  - Automatic HTTPS, rapid elasticity for burst exam seasons, and strict IAM / service-token authentication.

---

### D9. Campus & Institutional Hierarchy
- **Decision:** Single College Tenant -> Multiple Departments -> Multiple Programs -> Multiple Batches/Classes.
  - Multi-campus branch expansion is supported hierarchically through department-level campus tagging if required in future releases.

---

### D10. Deployment & Commercial Model
- **Decision:** Multi-Tenant Software-as-a-Service (SaaS).
  - One unified Postgres database with shared schema.
  - Every tenant row is strictly partitioned by `college_id uuid not null`.
  - Enforced by Postgres Row Level Security (RLS) on 100% of tables.
  - Super Admin oversees tenant subscription tiers, quotas, feature toggles, and global health.
