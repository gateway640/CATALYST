-- Catalyst Development Seed Data (NEVER run in production)
-- Creates 2 sample colleges and updates platform_settings defaults.
-- Note: User accounts (Super Admin, College Admins, Faculty, Students) should be
-- provisioned via the `provision-user` Edge Function or Supabase Auth Admin API
-- so `auth.users` and `auth.identities` remain valid.

INSERT INTO public.colleges (id, name, code, contact_email, pin_length, attendance_threshold_pct)
VALUES
  ('11111111-1111-1111-1111-111111111111', 'Apex Engineering College', 'aec', 'admin@aec.edu.example', 10, 75.00),
  ('22222222-2222-2222-2222-222222222222', 'Beacon Institute of Technology', 'bit', 'admin@bit.edu.example', 8, 80.00)
ON CONFLICT (code) DO NOTHING;

INSERT INTO public.college_settings (college_id, status, plan, omr_enabled, ai_enabled, max_students, max_faculty)
VALUES
  ('11111111-1111-1111-1111-111111111111', 'active', 'growth', true, true, 1000, 100),
  ('22222222-2222-2222-2222-222222222222', 'active', 'starter', false, false, 500, 50)
ON CONFLICT (college_id) DO NOTHING;
