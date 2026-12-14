-- Catalyst Migration 0016: Fix anti-escalation trigger execution context
-- Trigger guards MUST run as SECURITY INVOKER so current_user reflects the actual
-- caller role ('authenticated', 'service_role', 'postgres') rather than the definer.

GRANT USAGE ON SCHEMA private TO authenticated, service_role;

CREATE OR REPLACE FUNCTION private.prevent_profile_escalation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  IF current_user IN ('service_role', 'postgres', 'supabase_admin') THEN
    RETURN NEW;
  END IF;

  IF private.is_super_admin() THEN
    RETURN NEW;
  END IF;

  IF private.is_school_admin(OLD.school_id) THEN
    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.school_id IS DISTINCT FROM OLD.school_id THEN
      RAISE EXCEPTION 'Insufficient privilege: cannot alter role or school_id'
        USING ERRCODE = '42501';
    END IF;
    RETURN NEW;
  END IF;

  IF OLD.id = (SELECT auth.uid()) THEN
    IF NEW.role IS DISTINCT FROM OLD.role
       OR NEW.school_id IS DISTINCT FROM OLD.school_id
       OR NEW.status IS DISTINCT FROM OLD.status
       OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
      RAISE EXCEPTION 'Insufficient privilege: cannot escalate role, school, or status'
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

CREATE OR REPLACE FUNCTION private.prevent_school_flag_mutation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  IF current_user IN ('service_role', 'postgres', 'supabase_admin')
     OR private.is_super_admin() THEN
    RETURN NEW;
  END IF;

  IF NEW.code IS DISTINCT FROM OLD.code
     OR NEW.status IS DISTINCT FROM OLD.status
     OR NEW.omr_enabled IS DISTINCT FROM OLD.omr_enabled
     OR NEW.ai_enabled IS DISTINCT FROM OLD.ai_enabled
     OR NEW.quizzes_enabled IS DISTINCT FROM OLD.quizzes_enabled
     OR NEW.fees_enabled IS DISTINCT FROM OLD.fees_enabled
     OR NEW.certificates_enabled IS DISTINCT FROM OLD.certificates_enabled
     OR NEW.admissions_enabled IS DISTINCT FROM OLD.admissions_enabled
     OR NEW.hostel_enabled IS DISTINCT FROM OLD.hostel_enabled
     OR NEW.transport_enabled IS DISTINCT FROM OLD.transport_enabled
     OR NEW.library_enabled IS DISTINCT FROM OLD.library_enabled
     OR NEW.placements_enabled IS DISTINCT FROM OLD.placements_enabled
     OR NEW.allow_policy_overrides IS DISTINCT FROM OLD.allow_policy_overrides
     OR NEW.max_students IS DISTINCT FROM OLD.max_students
     OR NEW.max_faculty IS DISTINCT FROM OLD.max_faculty
     OR NEW.storage_quota_mb IS DISTINCT FROM OLD.storage_quota_mb
     OR NEW.maintenance_enabled IS DISTINCT FROM OLD.maintenance_enabled
     OR NEW.maintenance_message IS DISTINCT FROM OLD.maintenance_message
     OR NEW.maintenance_ends_at IS DISTINCT FROM OLD.maintenance_ends_at
     OR NEW.deleted_at IS DISTINCT FROM OLD.deleted_at THEN
    RAISE EXCEPTION 'Only Super Admin can change school flags, limits, suspension, or maintenance'
      USING ERRCODE = '42501';
  END IF;

  RETURN NEW;
END;
$$;
