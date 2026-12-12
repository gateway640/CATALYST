-- Catalyst Phase 1: Foundation Schema, Multi-Tenancy, RLS, Audit Log & Maintenance Mode
-- Target: PostgreSQL 17 (Supabase)

-- 1. Extensions & Private Schema
CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC;
GRANT USAGE ON SCHEMA private TO anon, authenticated, service_role;

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;

-- 2. Updated-At Trigger Function
CREATE OR REPLACE FUNCTION private.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- 3. Core Platform & Tenant Tables
CREATE TABLE public.platform_settings (
  id integer PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  maintenance_enabled boolean NOT NULL DEFAULT false,
  maintenance_message text NOT NULL DEFAULT 'Catalyst is undergoing scheduled maintenance. Please check back shortly.',
  maintenance_ends_at timestamptz,
  min_app_version text NOT NULL DEFAULT '1.0.0',
  platform_announcement text,
  updated_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  updated_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO public.platform_settings (id)
VALUES (1)
ON CONFLICT (id) DO NOTHING;

CREATE TABLE public.colleges (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL CHECK (char_length(trim(name)) >= 2),
  code text NOT NULL UNIQUE CHECK (code ~ '^[a-z0-9]{2,16}$'),
  logo_path text,
  address text,
  contact_email text,
  contact_phone text,
  pin_length integer NOT NULL DEFAULT 10 CHECK (pin_length BETWEEN 4 AND 16),
  attendance_threshold_pct numeric(5,2) NOT NULL DEFAULT 75.00 CHECK (attendance_threshold_pct BETWEEN 0 AND 100),
  attendance_edit_window_hours integer NOT NULL DEFAULT 24 CHECK (attendance_edit_window_hours >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz
);

CREATE INDEX idx_colleges_active ON public.colleges (deleted_at, code);

CREATE TABLE public.college_settings (
  college_id uuid PRIMARY KEY REFERENCES public.colleges(id) ON DELETE CASCADE,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'expired')),
  plan text NOT NULL DEFAULT 'trial' CHECK (plan IN ('trial', 'starter', 'growth', 'enterprise')),
  trial_ends_at timestamptz DEFAULT (now() + interval '30 days'),
  omr_enabled boolean NOT NULL DEFAULT false,
  ai_enabled boolean NOT NULL DEFAULT false,
  quizzes_enabled boolean NOT NULL DEFAULT true,
  fees_enabled boolean NOT NULL DEFAULT true,
  certificates_enabled boolean NOT NULL DEFAULT true,
  max_students integer NOT NULL DEFAULT 500 CHECK (max_students > 0),
  max_faculty integer NOT NULL DEFAULT 50 CHECK (max_faculty > 0),
  storage_quota_mb integer NOT NULL DEFAULT 2048 CHECK (storage_quota_mb > 0),
  maintenance_enabled boolean NOT NULL DEFAULT false,
  maintenance_message text,
  maintenance_ends_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_college_settings_status ON public.college_settings (status);

CREATE TABLE public.profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL CHECK (role IN ('super_admin', 'college_admin', 'faculty', 'student')),
  college_id uuid REFERENCES public.colleges(id) ON DELETE RESTRICT,
  full_name text NOT NULL CHECK (char_length(trim(full_name)) >= 1),
  email text,
  phone text,
  avatar_path text,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'suspended', 'invited')),
  must_change_password boolean NOT NULL DEFAULT true,
  last_login_at timestamptz,
  consent_accepted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  deleted_at timestamptz,
  CONSTRAINT chk_profile_college_role CHECK (
    (role = 'super_admin' AND college_id IS NULL) OR
    (role <> 'super_admin' AND college_id IS NOT NULL)
  )
);

CREATE INDEX idx_profiles_college_role ON public.profiles (college_id, role) WHERE deleted_at IS NULL;
CREATE INDEX idx_profiles_email ON public.profiles (email) WHERE email IS NOT NULL;

CREATE TABLE public.admins (
  id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  designation text NOT NULL DEFAULT 'College Administrator',
  is_primary boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_admins_college ON public.admins (college_id);

CREATE TABLE public.auth_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  identifier text NOT NULL,
  ip_address text NOT NULL DEFAULT 'unknown',
  failed_count integer NOT NULL DEFAULT 0 CHECK (failed_count >= 0),
  locked_until timestamptz,
  last_attempt_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (identifier, ip_address)
);

CREATE TABLE public.audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  actor_role text,
  college_id uuid REFERENCES public.colleges(id) ON DELETE SET NULL,
  action text NOT NULL,
  entity text NOT NULL,
  entity_id text,
  before_json jsonb,
  after_json jsonb,
  ip_address text,
  user_agent text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_audit_college_time ON public.audit_logs (college_id, created_at DESC);
CREATE INDEX idx_audit_actor_time ON public.audit_logs (actor_id, created_at DESC);

-- 4. Updated-At Triggers
CREATE TRIGGER trg_platform_settings_updated_at
  BEFORE UPDATE ON public.platform_settings
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_colleges_updated_at
  BEFORE UPDATE ON public.colleges
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_college_settings_updated_at
  BEFORE UPDATE ON public.college_settings
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

CREATE TRIGGER trg_admins_updated_at
  BEFORE UPDATE ON public.admins
  FOR EACH ROW EXECUTE FUNCTION private.set_updated_at();

-- 5. Security & Maintenance Helper Functions (Private Schema, SECURITY DEFINER)
CREATE OR REPLACE FUNCTION private.current_user_role()
RETURNS text
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT p.role
  FROM public.profiles p
  WHERE p.id = (SELECT auth.uid())
    AND p.deleted_at IS NULL
    AND p.status = 'active';
$$;

CREATE OR REPLACE FUNCTION private.current_user_college_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT p.college_id
  FROM public.profiles p
  WHERE p.id = (SELECT auth.uid())
    AND p.deleted_at IS NULL
    AND p.status = 'active';
$$;

CREATE OR REPLACE FUNCTION private.is_super_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT COALESCE(private.current_user_role() = 'super_admin', false);
$$;

CREATE OR REPLACE FUNCTION private.is_college_admin(target_college_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT COALESCE(
    private.current_user_role() = 'college_admin'
    AND private.current_user_college_id() = target_college_id,
    false
  );
$$;

CREATE OR REPLACE FUNCTION private.is_blocked_by_maintenance(target_college_id uuid DEFAULT NULL)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_global_maint boolean;
  v_college_id uuid;
  v_college_blocked boolean;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RETURN true;
  END IF;

  IF private.is_super_admin() THEN
    RETURN false;
  END IF;

  -- Non-active or missing profile is blocked
  IF private.current_user_role() IS NULL THEN
    RETURN true;
  END IF;

  SELECT ps.maintenance_enabled
  INTO v_global_maint
  FROM public.platform_settings ps
  WHERE ps.id = 1;

  IF COALESCE(v_global_maint, false) THEN
    RETURN true;
  END IF;

  v_college_id := COALESCE(target_college_id, private.current_user_college_id());

  IF v_college_id IS NOT NULL THEN
    SELECT (cs.maintenance_enabled OR cs.status IN ('suspended', 'expired'))
    INTO v_college_blocked
    FROM public.college_settings cs
    WHERE cs.college_id = v_college_id;

    IF COALESCE(v_college_blocked, false) THEN
      RETURN true;
    END IF;
  END IF;

  RETURN false;
END;
$$;

GRANT EXECUTE ON FUNCTION private.current_user_role() TO authenticated;
GRANT EXECUTE ON FUNCTION private.current_user_college_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_super_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_college_admin(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_blocked_by_maintenance(uuid) TO authenticated;

-- 6. Anti-Escalation & Append-Only Audit Triggers
CREATE OR REPLACE FUNCTION private.prevent_profile_escalation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  -- Allow privileged backend operations (migrations, postgres, service_role)
  IF current_setting('role', true) IN ('service_role', 'postgres', 'supabase_admin') THEN
    RETURN NEW;
  END IF;

  -- Super admins can manage profiles except changing their own super_admin status accidentally via RLS
  IF private.is_super_admin() THEN
    RETURN NEW;
  END IF;

  -- College admins can update non-privilege profile fields inside their own college
  IF private.is_college_admin(OLD.college_id) THEN
    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.college_id IS DISTINCT FROM OLD.college_id THEN
      RAISE EXCEPTION 'Insufficient privilege: cannot alter role or college_id'
        USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
  END IF;

  -- Self-updates: block all privilege/status mutations
  IF OLD.id = (SELECT auth.uid()) THEN
    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.college_id IS DISTINCT FROM OLD.college_id
       OR NEW.status IS DISTINCT FROM OLD.status
       OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
      RAISE EXCEPTION 'Insufficient privilege: cannot escalate role, college, or status'
        USING ERRCODE = '42501';
    END IF;

    IF OLD.must_change_password = false AND NEW.must_change_password = true THEN
      RAISE EXCEPTION 'Insufficient privilege: cannot toggle must_change_password'
        USING ERRCODE = '42501';
    END IF;

    RETURN NEW;
  END IF;

  RAISE EXCEPTION 'Insufficient privilege' USING ERRCODE = '42501';
END;
$$;

CREATE TRIGGER trg_profiles_anti_escalation
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION private.prevent_profile_escalation();

CREATE OR REPLACE FUNCTION private.prevent_audit_mutation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION 'audit_logs is append-only; UPDATE and DELETE are forbidden'
    USING ERRCODE = '42501';
END;
$$;

CREATE TRIGGER trg_audit_logs_immutable
  BEFORE UPDATE OR DELETE ON public.audit_logs
  FOR EACH ROW EXECUTE FUNCTION private.prevent_audit_mutation();

CREATE OR REPLACE FUNCTION private.write_audit_log()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor_id uuid;
  v_actor_role text;
  v_college_id uuid;
  v_entity_id text;
  v_before jsonb;
  v_after jsonb;
BEGIN
  v_actor_id := (SELECT auth.uid());
  v_actor_role := COALESCE(private.current_user_role(), current_setting('role', true));

  IF TG_OP = 'INSERT' THEN
    v_before := NULL;
    v_after := to_jsonb(NEW);
    v_entity_id := COALESCE(v_after->>'id', v_after->>'college_id');
  ELSIF TG_OP = 'UPDATE' THEN
    v_before := to_jsonb(OLD);
    v_after := to_jsonb(NEW);
    v_entity_id := COALESCE(v_after->>'id', v_after->>'college_id');
  ELSIF TG_OP = 'DELETE' THEN
    v_before := to_jsonb(OLD);
    v_after := NULL;
    v_entity_id := COALESCE(v_before->>'id', v_before->>'college_id');
  END IF;

  IF TG_TABLE_NAME = 'colleges' THEN
    v_college_id := NULLIF(COALESCE(v_after->>'id', v_before->>'id'), '')::uuid;
  ELSIF TG_TABLE_NAME = 'platform_settings' THEN
    v_college_id := NULL;
  ELSE
    v_college_id := NULLIF(COALESCE(v_after->>'college_id', v_before->>'college_id'), '')::uuid;
  END IF;

  INSERT INTO public.audit_logs (
    actor_id,
    actor_role,
    college_id,
    action,
    entity,
    entity_id,
    before_json,
    after_json
  ) VALUES (
    v_actor_id,
    v_actor_role,
    v_college_id,
    TG_OP,
    TG_TABLE_NAME,
    v_entity_id,
    v_before,
    v_after
  );

  RETURN NULL;
END;
$$;

CREATE TRIGGER trg_audit_platform_settings
  AFTER INSERT OR UPDATE OR DELETE ON public.platform_settings
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

CREATE TRIGGER trg_audit_colleges
  AFTER INSERT OR UPDATE OR DELETE ON public.colleges
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

CREATE TRIGGER trg_audit_college_settings
  AFTER INSERT OR UPDATE OR DELETE ON public.college_settings
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

CREATE TRIGGER trg_audit_profiles
  AFTER INSERT OR UPDATE OR DELETE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

CREATE TRIGGER trg_audit_admins
  AFTER INSERT OR UPDATE OR DELETE ON public.admins
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

-- 7. Safe Client Maintenance & Boot Context RPC
-- Allows an authenticated user blocked by per-college maintenance to see their college maintenance message.
CREATE OR REPLACE FUNCTION public.get_boot_status()
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_uid uuid;
  v_ps record;
  v_profile record;
  v_cs record;
BEGIN
  SELECT maintenance_enabled, maintenance_message, maintenance_ends_at, min_app_version, platform_announcement
  INTO v_ps
  FROM public.platform_settings
  WHERE id = 1;

  v_uid := (SELECT auth.uid());
  IF v_uid IS NULL THEN
    RETURN jsonb_build_object(
      'authenticated', false,
      'global_maintenance', COALESCE(v_ps.maintenance_enabled, false),
      'global_message', v_ps.maintenance_message,
      'global_ends_at', v_ps.maintenance_ends_at,
      'min_app_version', COALESCE(v_ps.min_app_version, '1.0.0'),
      'platform_announcement', v_ps.platform_announcement
    );
  END IF;

  SELECT id, role, college_id, status, deleted_at, must_change_password, consent_accepted_at
  INTO v_profile
  FROM public.profiles
  WHERE id = v_uid;

  IF v_profile.college_id IS NOT NULL THEN
    SELECT status, maintenance_enabled, maintenance_message, maintenance_ends_at
    INTO v_cs
    FROM public.college_settings
    WHERE college_id = v_profile.college_id;
  END IF;

  RETURN jsonb_build_object(
    'authenticated', true,
    'role', v_profile.role,
    'college_id', v_profile.college_id,
    'profile_status', v_profile.status,
    'is_deleted', (v_profile.deleted_at IS NOT NULL),
    'must_change_password', COALESCE(v_profile.must_change_password, true),
    'consent_accepted', (v_profile.consent_accepted_at IS NOT NULL),
    'global_maintenance', COALESCE(v_ps.maintenance_enabled, false),
    'global_message', v_ps.maintenance_message,
    'global_ends_at', v_ps.maintenance_ends_at,
    'college_maintenance', COALESCE(v_cs.maintenance_enabled, false),
    'college_message', v_cs.maintenance_message,
    'college_ends_at', v_cs.maintenance_ends_at,
    'college_status', v_cs.status,
    'min_app_version', COALESCE(v_ps.min_app_version, '1.0.0'),
    'platform_announcement', v_ps.platform_announcement
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_boot_status() TO anon, authenticated;

-- 8. Row Level Security (100% of tables)
ALTER TABLE public.platform_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.colleges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.college_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.auth_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Table Grants (explicit least privilege)
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anon, authenticated;
GRANT SELECT ON public.platform_settings TO anon, authenticated;
GRANT UPDATE ON public.platform_settings TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.colleges TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.college_settings TO authenticated;
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.admins TO authenticated;
GRANT SELECT ON public.audit_logs TO authenticated;
-- auth_attempts: NO grants to anon or authenticated (service_role only)

-- platform_settings policies
CREATE POLICY platform_settings_select_all
  ON public.platform_settings FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY platform_settings_update_super_admin
  ON public.platform_settings FOR UPDATE
  TO authenticated
  USING ((SELECT private.is_super_admin()))
  WITH CHECK ((SELECT private.is_super_admin()));

-- colleges policies
CREATE POLICY colleges_select_policy
  ON public.colleges FOR SELECT
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      id = (SELECT private.current_user_college_id())
      AND deleted_at IS NULL
      AND NOT (SELECT private.is_blocked_by_maintenance(id))
    )
  );

CREATE POLICY colleges_insert_super_admin
  ON public.colleges FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY colleges_update_policy
  ON public.colleges FOR UPDATE
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      (SELECT private.is_college_admin(id))
      AND deleted_at IS NULL
      AND NOT (SELECT private.is_blocked_by_maintenance(id))
    )
  )
  WITH CHECK (
    (SELECT private.is_super_admin())
    OR (
      (SELECT private.is_college_admin(id))
      AND deleted_at IS NULL
      AND NOT (SELECT private.is_blocked_by_maintenance(id))
    )
  );

CREATE POLICY colleges_delete_super_admin
  ON public.colleges FOR DELETE
  TO authenticated
  USING ((SELECT private.is_super_admin()));

-- college_settings policies
CREATE POLICY college_settings_select_policy
  ON public.college_settings FOR SELECT
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      college_id = (SELECT private.current_user_college_id())
      AND NOT (SELECT private.is_blocked_by_maintenance(college_id))
    )
  );

CREATE POLICY college_settings_insert_super_admin
  ON public.college_settings FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY college_settings_update_super_admin
  ON public.college_settings FOR UPDATE
  TO authenticated
  USING ((SELECT private.is_super_admin()))
  WITH CHECK ((SELECT private.is_super_admin()));

-- profiles policies
CREATE POLICY profiles_select_policy
  ON public.profiles FOR SELECT
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance(college_id))
      AND (
        id = (SELECT auth.uid())
        OR (
          college_id = (SELECT private.current_user_college_id())
          AND deleted_at IS NULL
          AND (SELECT private.current_user_role()) IN ('college_admin', 'faculty')
        )
      )
    )
  );

CREATE POLICY profiles_update_policy
  ON public.profiles FOR UPDATE
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance(college_id))
      AND (
        id = (SELECT auth.uid())
        OR (
          (SELECT private.is_college_admin(college_id))
          AND role IN ('faculty', 'student')
        )
      )
    )
  )
  WITH CHECK (
    (SELECT private.is_super_admin())
    OR (
      NOT (SELECT private.is_blocked_by_maintenance(college_id))
      AND (
        id = (SELECT auth.uid())
        OR (
          (SELECT private.is_college_admin(college_id))
          AND role IN ('faculty', 'student')
        )
      )
    )
  );

-- admins policies
CREATE POLICY admins_select_policy
  ON public.admins FOR SELECT
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      (SELECT private.is_college_admin(college_id))
      AND NOT (SELECT private.is_blocked_by_maintenance(college_id))
    )
  );

CREATE POLICY admins_manage_super_admin
  ON public.admins FOR ALL
  TO authenticated
  USING ((SELECT private.is_super_admin()))
  WITH CHECK ((SELECT private.is_super_admin()));

-- audit_logs policies (append-only, read-only for super_admin and own college_admin)
CREATE POLICY audit_logs_select_policy
  ON public.audit_logs FOR SELECT
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR (
      college_id IS NOT NULL
      AND (SELECT private.is_college_admin(college_id))
      AND NOT (SELECT private.is_blocked_by_maintenance(college_id))
    )
  );

-- 9. Realtime Publication for Instant Maintenance & Platform Updates
ALTER PUBLICATION supabase_realtime ADD TABLE public.platform_settings;
ALTER PUBLICATION supabase_realtime ADD TABLE public.college_settings;
