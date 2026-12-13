-- Catalyst Migration 0014: Security Helpers, Triggers, Complete RLS Matrix & Storage Policies

-- =============================================================================
-- 1. SECURITY, QUOTA & AUDIT TRIGGER HELPERS (private schema)
-- =============================================================================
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

CREATE OR REPLACE FUNCTION private.current_user_school_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT p.school_id
  FROM public.profiles p
  WHERE p.id = (SELECT auth.uid())
    AND p.deleted_at IS NULL
    AND p.status = 'active';
$$;

CREATE OR REPLACE FUNCTION private.current_user_faculty_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT id FROM public.faculty WHERE profile_id = (SELECT auth.uid()) LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION private.current_user_student_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT id FROM public.students WHERE profile_id = (SELECT auth.uid()) LIMIT 1;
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

CREATE OR REPLACE FUNCTION private.is_school_admin(target_school_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT COALESCE(
    private.current_user_role() = 'school_admin'
    AND target_school_id IS NOT NULL
    AND private.current_user_school_id() = target_school_id,
    false
  );
$$;

CREATE OR REPLACE FUNCTION private.is_faculty_assigned_section(
  p_section_id uuid DEFAULT NULL,
  p_subject_id uuid DEFAULT NULL
)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.teaching_assignments ta
    WHERE ta.faculty_id = private.current_user_faculty_id()
      AND (p_section_id IS NULL OR ta.section_id = p_section_id)
      AND (p_subject_id IS NULL OR ta.subject_id = p_subject_id)
  );
$$;

CREATE OR REPLACE FUNCTION private.is_student_cross_elective(p_subject_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.course_registrations cr
    WHERE cr.student_id = private.current_user_student_id()
      AND cr.subject_id = p_subject_id
      AND cr.is_cross_school = true
      AND cr.status IN ('approved', 'registered')
  );
$$;

CREATE OR REPLACE FUNCTION private.can_override_shared_policy(target_school_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT COALESCE(
    private.is_school_admin(target_school_id)
    AND (
      COALESCE((SELECT allow_school_policy_overrides FROM public.institution_settings WHERE id = 1), false)
      OR COALESCE((SELECT s.allow_policy_overrides FROM public.schools s WHERE s.id = target_school_id), false)
    ),
    false
  );
$$;

CREATE OR REPLACE FUNCTION private.is_blocked_by_maintenance(target_school_id uuid DEFAULT NULL)
RETURNS boolean
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_global_maint boolean;
  v_school_id uuid;
  v_school_blocked boolean;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RETURN true;
  END IF;

  IF private.is_super_admin() THEN
    RETURN false;
  END IF;

  IF private.current_user_role() IS NULL THEN
    RETURN true;
  END IF;

  SELECT maintenance_enabled INTO v_global_maint
  FROM public.institution_settings WHERE id = 1;

  IF COALESCE(v_global_maint, false) THEN
    RETURN true;
  END IF;

  v_school_id := COALESCE(target_school_id, private.current_user_school_id());

  IF v_school_id IS NOT NULL THEN
    SELECT (s.maintenance_enabled OR s.status <> 'active' OR s.deleted_at IS NOT NULL)
    INTO v_school_blocked
    FROM public.schools s
    WHERE s.id = v_school_id;

    IF COALESCE(v_school_blocked, true) THEN
      RETURN true;
    END IF;
  END IF;

  RETURN false;
END;
$$;

CREATE OR REPLACE FUNCTION private.check_faculty_quota()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_max_faculty integer;
  v_current_count integer;
BEGIN
  SELECT max_faculty INTO v_max_faculty
  FROM public.schools WHERE id = NEW.school_id;

  IF v_max_faculty IS NOT NULL AND v_max_faculty > 0 THEN
    SELECT count(*) INTO v_current_count
    FROM public.faculty
    WHERE school_id = NEW.school_id AND is_active = true;

    IF v_current_count >= v_max_faculty THEN
      RAISE EXCEPTION 'School has reached its faculty quota limit of %', v_max_faculty
        USING ERRCODE = 'P0001';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION private.check_student_quota()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_max_students integer;
  v_current_count integer;
BEGIN
  SELECT max_students INTO v_max_students
  FROM public.schools WHERE id = NEW.school_id;

  IF v_max_students IS NOT NULL AND v_max_students > 0 THEN
    SELECT count(*) INTO v_current_count
    FROM public.students
    WHERE school_id = NEW.school_id AND is_active = true;

    IF v_current_count >= v_max_students THEN
      RAISE EXCEPTION 'School has reached its student quota limit of %', v_max_students
        USING ERRCODE = 'P0001';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION private.prevent_profile_escalation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF current_setting('role', true) IN ('service_role', 'postgres', 'supabase_admin') THEN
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
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF current_setting('role', true) IN ('service_role', 'postgres', 'supabase_admin')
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

DROP TRIGGER IF EXISTS trg_schools_protect_flags ON public.schools;
CREATE TRIGGER trg_schools_protect_flags
  BEFORE UPDATE ON public.schools
  FOR EACH ROW EXECUTE FUNCTION private.prevent_school_flag_mutation();

CREATE OR REPLACE FUNCTION private.write_audit_log()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor_id uuid;
  v_actor_role text;
  v_school_id uuid;
  v_entity_id text;
  v_before jsonb;
  v_after jsonb;
BEGIN
  v_actor_id := (SELECT auth.uid());
  v_actor_role := COALESCE(private.current_user_role(), current_setting('role', true));

  IF TG_OP = 'INSERT' THEN
    v_before := NULL;
    v_after := to_jsonb(NEW);
    v_entity_id := COALESCE(v_after->>'id', v_after->>'school_id');
  ELSIF TG_OP = 'UPDATE' THEN
    v_before := to_jsonb(OLD);
    v_after := to_jsonb(NEW);
    v_entity_id := COALESCE(v_after->>'id', v_after->>'school_id');
  ELSIF TG_OP = 'DELETE' THEN
    v_before := to_jsonb(OLD);
    v_after := NULL;
    v_entity_id := COALESCE(v_before->>'id', v_before->>'school_id');
  END IF;

  IF TG_TABLE_NAME = 'schools' THEN
    v_school_id := NULLIF(COALESCE(v_after->>'id', v_before->>'id'), '')::uuid;
  ELSIF TG_TABLE_NAME IN ('institution', 'institution_settings') THEN
    v_school_id := NULL;
  ELSIF TG_TABLE_NAME = 'cross_school_requests' THEN
    v_school_id := NULLIF(COALESCE(v_after->>'source_school_id', v_before->>'source_school_id'), '')::uuid;
  ELSE
    v_school_id := NULLIF(COALESCE(v_after->>'school_id', v_before->>'school_id'), '')::uuid;
  END IF;

  INSERT INTO public.audit_logs (
    actor_id, actor_role, school_id, action, entity, entity_id, before_json, after_json
  ) VALUES (
    v_actor_id, v_actor_role, v_school_id, TG_OP, TG_TABLE_NAME, v_entity_id, v_before, v_after
  );

  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS trg_audit_schools ON public.schools;
CREATE TRIGGER trg_audit_schools
  AFTER INSERT OR UPDATE OR DELETE ON public.schools
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

DROP TRIGGER IF EXISTS trg_audit_institution ON public.institution;
CREATE TRIGGER trg_audit_institution
  AFTER INSERT OR UPDATE ON public.institution
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

DROP TRIGGER IF EXISTS trg_audit_institution_settings ON public.institution_settings;
CREATE TRIGGER trg_audit_institution_settings
  AFTER INSERT OR UPDATE ON public.institution_settings
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

DROP TRIGGER IF EXISTS trg_audit_cross_school_requests ON public.cross_school_requests;
CREATE TRIGGER trg_audit_cross_school_requests
  AFTER INSERT OR UPDATE OR DELETE ON public.cross_school_requests
  FOR EACH ROW EXECUTE FUNCTION private.write_audit_log();

GRANT EXECUTE ON FUNCTION private.current_user_role() TO authenticated;
GRANT EXECUTE ON FUNCTION private.current_user_school_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.current_user_faculty_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.current_user_student_id() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_super_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_school_admin(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_faculty_assigned_section(uuid, uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_student_cross_elective(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.can_override_shared_policy(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_blocked_by_maintenance(uuid) TO authenticated;

-- =============================================================================
-- 2. INSTITUTION, SCHOOLS & CORE IDENTITY POLICIES
-- =============================================================================
CREATE POLICY institution_select_all ON public.institution
  FOR SELECT TO anon, authenticated
  USING (true);

CREATE POLICY institution_update_sa ON public.institution
  FOR UPDATE TO authenticated
  USING (private.is_super_admin())
  WITH CHECK (private.is_super_admin());

CREATE POLICY inst_settings_select_all ON public.institution_settings
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY inst_settings_update_sa ON public.institution_settings
  FOR UPDATE TO authenticated
  USING (private.is_super_admin())
  WITH CHECK (private.is_super_admin());

CREATE POLICY schools_select_policy ON public.schools
  FOR SELECT TO authenticated
  USING (
    private.is_super_admin()
    OR (
      deleted_at IS NULL
      AND status = 'active'
      AND NOT private.is_blocked_by_maintenance(NULL)
    )
  );

CREATE POLICY schools_sa_insert ON public.schools
  FOR INSERT TO authenticated
  WITH CHECK (private.is_super_admin());

CREATE POLICY schools_update_policy ON public.schools
  FOR UPDATE TO authenticated
  USING (
    private.is_super_admin()
    OR (private.is_school_admin(id) AND NOT private.is_blocked_by_maintenance(id))
  )
  WITH CHECK (
    private.is_super_admin()
    OR (private.is_school_admin(id) AND NOT private.is_blocked_by_maintenance(id))
  );

CREATE POLICY schools_sa_delete ON public.schools
  FOR DELETE TO authenticated
  USING (private.is_super_admin());

CREATE POLICY profiles_select_policy ON public.profiles
  FOR SELECT TO authenticated
  USING (
    private.is_super_admin()
    OR id = (SELECT auth.uid())
    OR (
      NOT private.is_blocked_by_maintenance(school_id)
      AND school_id = private.current_user_school_id()
    )
    OR (
      private.current_user_role() = 'faculty'
      AND NOT private.is_blocked_by_maintenance(NULL)
      AND (
        EXISTS (
          SELECT 1 FROM public.students st
          JOIN public.class_enrollments ce ON ce.student_id = st.id AND ce.status = 'active'
          JOIN public.teaching_assignments ta ON ta.section_id = ce.section_id
          WHERE st.profile_id = profiles.id
            AND ta.faculty_id = private.current_user_faculty_id()
        )
        OR EXISTS (
          SELECT 1 FROM public.students st
          JOIN public.course_registrations cr ON cr.student_id = st.id AND cr.status IN ('approved', 'registered')
          JOIN public.teaching_assignments ta ON ta.subject_id = cr.subject_id
          WHERE st.profile_id = profiles.id
            AND ta.faculty_id = private.current_user_faculty_id()
        )
      )
    )
  );

CREATE POLICY profiles_update_policy ON public.profiles
  FOR UPDATE TO authenticated
  USING (
    private.is_super_admin()
    OR id = (SELECT auth.uid())
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  )
  WITH CHECK (
    private.is_super_admin()
    OR id = (SELECT auth.uid())
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  );

CREATE POLICY admins_select_policy ON public.admins
  FOR SELECT TO authenticated
  USING (
    private.is_super_admin()
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  );

CREATE POLICY admins_sa_all ON public.admins
  FOR ALL TO authenticated
  USING (private.is_super_admin())
  WITH CHECK (private.is_super_admin());

CREATE POLICY auth_attempts_deny_all ON public.auth_attempts
  FOR ALL TO anon, authenticated
  USING (false)
  WITH CHECK (false);

CREATE POLICY audit_logs_select_policy ON public.audit_logs
  FOR SELECT TO authenticated
  USING (
    private.is_super_admin()
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  );

CREATE POLICY sa_all_domain_events ON public.domain_events
  FOR ALL TO authenticated
  USING (private.is_super_admin())
  WITH CHECK (private.is_super_admin());

CREATE POLICY sa_all_impersonation_sessions ON public.impersonation_sessions
  FOR ALL TO authenticated
  USING (private.is_super_admin())
  WITH CHECK (private.is_super_admin());

CREATE POLICY import_jobs_policy ON public.import_jobs
  FOR ALL TO authenticated
  USING (
    private.is_super_admin()
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  )
  WITH CHECK (
    private.is_super_admin()
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  );

CREATE POLICY notification_rules_policy ON public.notification_rules
  FOR ALL TO authenticated
  USING (
    private.is_super_admin()
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  )
  WITH CHECK (
    private.is_super_admin()
    OR (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  );

-- =============================================================================
-- 3. CROSS-SCHOOL REQUESTS POLICIES
-- =============================================================================
CREATE POLICY cross_school_requests_sa_all ON public.cross_school_requests
  FOR ALL TO authenticated
  USING (private.is_super_admin())
  WITH CHECK (private.is_super_admin());

CREATE POLICY cross_school_requests_school_admin_all ON public.cross_school_requests
  FOR ALL TO authenticated
  USING (
    (private.is_school_admin(source_school_id) AND NOT private.is_blocked_by_maintenance(source_school_id))
    OR (private.is_school_admin(target_school_id) AND NOT private.is_blocked_by_maintenance(target_school_id))
  )
  WITH CHECK (
    (private.is_school_admin(source_school_id) AND NOT private.is_blocked_by_maintenance(source_school_id))
    OR (private.is_school_admin(target_school_id) AND NOT private.is_blocked_by_maintenance(target_school_id))
  );

CREATE POLICY cross_school_requests_member_policy ON public.cross_school_requests
  FOR SELECT TO authenticated
  USING (
    requested_by = (SELECT auth.uid())
    OR student_id = private.current_user_student_id()
    OR faculty_id = private.current_user_faculty_id()
  );

CREATE POLICY cross_school_requests_member_insert ON public.cross_school_requests
  FOR INSERT TO authenticated
  WITH CHECK (
    requested_by = (SELECT auth.uid())
    AND source_school_id = private.current_user_school_id()
    AND NOT private.is_blocked_by_maintenance(source_school_id)
  );

-- =============================================================================
-- 4. COLLEGE-WIDE SHARED DEFAULTS WITH CONTROLLED SCHOOL OVERRIDES
-- =============================================================================
DO $$
DECLARE
  shared_tbl text;
BEGIN
  FOREACH shared_tbl IN ARRAY ARRAY[
    'academic_years', 'terms', 'holidays', 'grading_schemes', 'certificate_templates', 'omr_templates'
  ]
  LOOP
    EXECUTE format('
      CREATE POLICY %I ON public.%I
        FOR ALL TO authenticated
        USING (private.is_super_admin())
        WITH CHECK (private.is_super_admin());', 'sa_all_' || shared_tbl, shared_tbl);

    EXECUTE format('
      CREATE POLICY %I ON public.%I
        FOR SELECT TO authenticated
        USING (
          NOT private.is_blocked_by_maintenance(NULL)
          AND (school_id IS NULL OR school_id = private.current_user_school_id())
        );', 'members_select_' || shared_tbl, shared_tbl);

    EXECUTE format('
      CREATE POLICY %I ON public.%I
        FOR ALL TO authenticated
        USING (
          school_id IS NOT NULL
          AND private.can_override_shared_policy(school_id)
          AND NOT private.is_blocked_by_maintenance(school_id)
        )
        WITH CHECK (
          school_id IS NOT NULL
          AND private.can_override_shared_policy(school_id)
          AND NOT private.is_blocked_by_maintenance(school_id)
        );', 'school_override_' || shared_tbl, shared_tbl);
  END LOOP;
END $$;

-- =============================================================================
-- 5. HYBRID INSTITUTION + SCHOOL CATALOGS (HOSTELS, BUSES, LIBRARY, CLUBS, DRIVES, SCHOLARSHIPS)
-- =============================================================================
DO $$
DECLARE
  cat_tbl text;
BEGIN
  FOREACH cat_tbl IN ARRAY ARRAY[
    'hostels', 'transport_routes', 'library_books', 'campus_clubs', 'placement_drives', 'scholarships'
  ]
  LOOP
    EXECUTE format('
      CREATE POLICY %I ON public.%I
        FOR ALL TO authenticated
        USING (private.is_super_admin())
        WITH CHECK (private.is_super_admin());', 'sa_all_' || cat_tbl, cat_tbl);

    EXECUTE format('
      CREATE POLICY %I ON public.%I
        FOR SELECT TO authenticated
        USING (
          NOT private.is_blocked_by_maintenance(NULL)
          AND (school_id IS NULL OR school_id = private.current_user_school_id())
        );', 'members_select_' || cat_tbl, cat_tbl);

    EXECUTE format('
      CREATE POLICY %I ON public.%I
        FOR ALL TO authenticated
        USING (
          school_id IS NOT NULL
          AND private.is_school_admin(school_id)
          AND NOT private.is_blocked_by_maintenance(school_id)
        )
        WITH CHECK (
          school_id IS NOT NULL
          AND private.is_school_admin(school_id)
          AND NOT private.is_blocked_by_maintenance(school_id)
        );', 'school_admin_all_' || cat_tbl, cat_tbl);
  END LOOP;
END $$;

-- =============================================================================
-- 6. GENERAL SCHOOL-SCOPED TABLES + ROLE-TAILORED POLICIES
-- =============================================================================
-- Batch A: Standard School Read + Admin/SuperAdmin Full Manage
DO $$
DECLARE
  tbl text;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
    'departments', 'programs', 'classes', 'sections', 'subjects', 'rooms',
    'program_subjects', 'timetable_slots', 'academic_calendar_events',
    'fee_structures', 'hostel_rooms', 'hostel_mess_menus', 'campus_events',
    'feedback_surveys'
  ]
  LOOP
    EXECUTE format('
      CREATE POLICY %I ON public.%I FOR ALL TO authenticated
      USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());',
      'sa_all_' || tbl, tbl);

    EXECUTE format('
      CREATE POLICY %I ON public.%I FOR ALL TO authenticated
      USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
      WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));',
      'school_admin_all_' || tbl, tbl);

    EXECUTE format('
      CREATE POLICY %I ON public.%I FOR SELECT TO authenticated
      USING (
        NOT private.is_blocked_by_maintenance(NULL)
        AND (
          school_id = private.current_user_school_id()
          OR (
            ''%s'' IN (''sections'', ''classes'', ''subjects'', ''departments'', ''programs'', ''hostel_rooms'', ''hostel_mess_menus'', ''campus_events'')
            AND EXISTS (
              SELECT 1 FROM public.schools s WHERE s.id = school_id AND s.status = ''active'' AND s.deleted_at IS NULL
            )
          )
        )
      );', 'members_select_' || tbl, tbl, tbl);
  END LOOP;
END $$;

-- Allow faculty to manage sections within their assigned classes
CREATE POLICY faculty_manage_assigned_sections ON public.sections
  FOR ALL TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND school_id = private.current_user_school_id()
    AND private.is_faculty_assigned_section(id, NULL)
  )
  WITH CHECK (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND school_id = private.current_user_school_id()
  );

-- Faculty Directory & Permissions
CREATE POLICY sa_all_faculty ON public.faculty FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_faculty ON public.faculty FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY members_select_faculty ON public.faculty FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(NULL)
    AND (school_id = private.current_user_school_id() OR profile_id = (SELECT auth.uid()))
  );

CREATE POLICY sa_all_faculty_permissions ON public.faculty_permissions FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_faculty_permissions ON public.faculty_permissions FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_read_own_permissions ON public.faculty_permissions FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND faculty_id = private.current_user_faculty_id()
  );

-- Students & Class Enrollments (including Cross-School Visiting Faculty & Open Electives)
CREATE POLICY sa_all_students ON public.students FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_students ON public.students FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY student_select_self ON public.students FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND profile_id = (SELECT auth.uid()));
CREATE POLICY faculty_select_students ON public.students FOR SELECT TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(NULL)
    AND (
      school_id = private.current_user_school_id()
      OR EXISTS (
        SELECT 1 FROM public.class_enrollments ce
        JOIN public.teaching_assignments ta ON ta.section_id = ce.section_id
        WHERE ce.student_id = students.id AND ce.status = 'active'
          AND ta.faculty_id = private.current_user_faculty_id()
      )
      OR EXISTS (
        SELECT 1 FROM public.course_registrations cr
        JOIN public.teaching_assignments ta ON ta.subject_id = cr.subject_id
        WHERE cr.student_id = students.id AND cr.status IN ('approved', 'registered')
          AND ta.faculty_id = private.current_user_faculty_id()
      )
    )
  );

CREATE POLICY sa_all_class_enrollments ON public.class_enrollments FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_class_enrollments ON public.class_enrollments FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_class_enrollments ON public.class_enrollments FOR SELECT TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(section_id, NULL))
  );
CREATE POLICY student_select_own_enrollments ON public.class_enrollments FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

-- Teaching Assignments & Timetables (support visiting cross-school teaching)
CREATE POLICY sa_all_teaching_assignments ON public.teaching_assignments FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_teaching_assignments ON public.teaching_assignments FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY members_select_teaching_assignments ON public.teaching_assignments FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(NULL)
    AND (
      school_id = private.current_user_school_id()
      OR faculty_id = private.current_user_faculty_id()
      OR private.is_student_cross_elective(subject_id)
    )
  );

CREATE POLICY sa_all_timetables ON public.timetables FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_timetables ON public.timetables FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY members_select_timetables ON public.timetables FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(NULL)
    AND (
      school_id = private.current_user_school_id()
      OR faculty_id = private.current_user_faculty_id()
      OR private.is_student_cross_elective(subject_id)
    )
  );

CREATE POLICY sa_all_timetable_subs ON public.timetable_substitutions FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_timetable_subs ON public.timetable_substitutions FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY staff_select_timetable_subs ON public.timetable_substitutions FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR original_faculty_id = private.current_user_faculty_id() OR substitute_faculty_id = private.current_user_faculty_id())
  );

-- Attendance & Leave
CREATE POLICY sa_all_att_sessions ON public.attendance_sessions FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_att_sessions ON public.attendance_sessions FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_att_sessions ON public.attendance_sessions FOR ALL TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(section_id, subject_id))
  )
  WITH CHECK (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(section_id, subject_id))
  );
CREATE POLICY student_select_att_sessions ON public.attendance_sessions FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_student_cross_elective(subject_id))
  );

CREATE POLICY sa_all_att_records ON public.attendance_records FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_att_records ON public.attendance_records FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_att_records ON public.attendance_records FOR ALL TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id()
         OR EXISTS (SELECT 1 FROM public.attendance_sessions ases WHERE ases.id = session_id AND private.is_faculty_assigned_section(ases.section_id, ases.subject_id)))
  )
  WITH CHECK (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
  );
CREATE POLICY student_select_own_att_records ON public.attendance_records FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id());

CREATE POLICY sa_all_att_summary ON public.attendance_summary FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_select_att_summary ON public.attendance_summary FOR SELECT TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_att_summary ON public.attendance_summary FOR SELECT TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(NULL, subject_id))
  );
CREATE POLICY student_select_own_att_summary ON public.attendance_summary FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id());

CREATE POLICY sa_all_att_corr ON public.attendance_corrections FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_att_corr ON public.attendance_corrections FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_att_corr ON public.attendance_corrections FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id())
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());

CREATE POLICY sa_all_leave_requests ON public.leave_requests FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_leave_requests ON public.leave_requests FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_leave_requests ON public.leave_requests FOR SELECT TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND school_id = private.current_user_school_id()
    AND (applicant_role = 'student' OR applicant_id = (SELECT auth.uid()))
  );
CREATE POLICY users_manage_own_leave_requests ON public.leave_requests FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND applicant_id = (SELECT auth.uid()))
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND applicant_id = (SELECT auth.uid()) AND school_id = private.current_user_school_id());

-- Exams, Marks, Results, Revaluation, Hall Tickets, Papers, Quizzes & OMR
CREATE POLICY sa_all_exams ON public.exams FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_exams ON public.exams FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_exams ON public.exams FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id())
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());
CREATE POLICY students_select_exams ON public.exams FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());

CREATE POLICY sa_all_exam_subjects ON public.exam_subjects FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_exam_subjects ON public.exam_subjects FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_exam_subjects ON public.exam_subjects FOR ALL TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(section_id, subject_id))
  )
  WITH CHECK (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(section_id, subject_id))
  );
CREATE POLICY students_select_exam_subjects ON public.exam_subjects FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_student_cross_elective(subject_id))
  );

CREATE POLICY sa_all_exam_marks ON public.exam_marks FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_exam_marks ON public.exam_marks FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_exam_marks ON public.exam_marks FOR ALL TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id()
         OR EXISTS (SELECT 1 FROM public.exam_subjects es WHERE es.id = exam_subject_id AND private.is_faculty_assigned_section(es.section_id, es.subject_id)))
  )
  WITH CHECK (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
  );
CREATE POLICY students_select_published_marks ON public.exam_marks FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id() AND status = 'published');

CREATE POLICY sa_all_results ON public.results FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_results ON public.results FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_results ON public.results FOR SELECT TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());
CREATE POLICY student_select_own_results ON public.results FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY sa_all_result_subjects ON public.result_subjects FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_result_subjects ON public.result_subjects FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_result_subjects ON public.result_subjects FOR SELECT TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());
CREATE POLICY student_select_own_result_subjects ON public.result_subjects FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(NULL)
    AND EXISTS (SELECT 1 FROM public.results r WHERE r.id = result_id AND r.student_id = private.current_user_student_id())
  );

DO $$
DECLARE
  staff_tbl text;
BEGIN
  FOREACH staff_tbl IN ARRAY ARRAY[
    'question_banks', 'questions', 'question_papers',
    'omr_exams', 'omr_scans', 'omr_results', 'omr_scan_batches'
  ]
  LOOP
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());', 'sa_all_' || staff_tbl, staff_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id)) WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));', 'school_admin_all_' || staff_tbl, staff_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.current_user_role() = ''faculty'' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id()) WITH CHECK (private.current_user_role() = ''faculty'' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());', 'faculty_all_' || staff_tbl, staff_tbl);
  END LOOP;
END $$;

CREATE POLICY sa_all_model_papers ON public.model_papers FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_model_papers ON public.model_papers FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_model_papers ON public.model_papers FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(NULL, subject_id)))
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY student_select_model_papers ON public.model_papers FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND visibility = 'students'
    AND (school_id = private.current_user_school_id() OR private.is_student_cross_elective(subject_id))
  );

CREATE POLICY sa_all_quizzes ON public.quizzes FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_quizzes ON public.quizzes FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_quizzes ON public.quizzes FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(section_id, subject_id)))
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY student_select_quizzes ON public.quizzes FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND is_published = true
    AND (school_id = private.current_user_school_id() OR private.is_student_cross_elective(subject_id))
  );

CREATE POLICY sa_all_quiz_questions ON public.quiz_questions FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_quiz_questions ON public.quiz_questions FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_quiz_questions ON public.quiz_questions FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id())
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());
CREATE POLICY student_select_quiz_questions ON public.quiz_questions FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND EXISTS (
      SELECT 1 FROM public.quizzes q
      WHERE q.id = quiz_id AND q.is_published = true
        AND (q.school_id = private.current_user_school_id() OR private.is_student_cross_elective(q.subject_id))
    )
  );

DO $$
DECLARE
  attempt_tbl text;
BEGIN
  FOREACH attempt_tbl IN ARRAY ARRAY['quiz_attempts', 'quiz_answers']
  LOOP
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());', 'sa_all_' || attempt_tbl, attempt_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id)) WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));', 'school_admin_all_' || attempt_tbl, attempt_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR SELECT TO authenticated USING (private.current_user_role() = ''faculty'' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());', 'faculty_select_' || attempt_tbl, attempt_tbl);
  END LOOP;
END $$;

CREATE POLICY student_own_quiz_attempts ON public.quiz_attempts FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_quiz_answers ON public.quiz_answers FOR ALL TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(NULL)
    AND EXISTS (SELECT 1 FROM public.quiz_attempts qa WHERE qa.id = attempt_id AND qa.student_id = private.current_user_student_id())
  )
  WITH CHECK (
    NOT private.is_blocked_by_maintenance(NULL)
    AND EXISTS (SELECT 1 FROM public.quiz_attempts qa WHERE qa.id = attempt_id AND qa.student_id = private.current_user_student_id())
  );

-- LMS, Course Registrations, Mentoring, Syllabus, Documents, Fees, Certificates, Student Services
CREATE POLICY sa_all_course_regs ON public.course_registrations FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_course_regs ON public.course_registrations FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_course_regs ON public.course_registrations FOR SELECT TO authenticated
  USING (
    private.current_user_role() = 'faculty'
    AND NOT private.is_blocked_by_maintenance(school_id)
    AND (school_id = private.current_user_school_id() OR private.is_faculty_assigned_section(NULL, subject_id))
  );
CREATE POLICY students_own_course_regs ON public.course_registrations FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id());

DO $$
DECLARE
  lms_tbl text;
BEGIN
  FOREACH lms_tbl IN ARRAY ARRAY['syllabus_units', 'syllabus_progress', 'study_materials', 'assignments']
  LOOP
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());', 'sa_all_' || lms_tbl, lms_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id)) WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));', 'school_admin_all_' || lms_tbl, lms_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.current_user_role() = ''faculty'' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id()) WITH CHECK (private.current_user_role() = ''faculty'' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());', 'faculty_manage_' || lms_tbl, lms_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR SELECT TO authenticated USING (NOT private.is_blocked_by_maintenance(school_id) AND (school_id = private.current_user_school_id() OR %s));',
      'members_select_' || lms_tbl,
      lms_tbl,
      CASE WHEN lms_tbl = 'syllabus_progress' THEN 'false' ELSE 'private.is_student_cross_elective(subject_id)' END
    );
  END LOOP;
END $$;

CREATE POLICY sa_all_assign_subs ON public.assignment_submissions FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_assign_subs ON public.assignment_submissions FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_assign_subs ON public.assignment_submissions FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id())
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());
CREATE POLICY students_own_assign_subs ON public.assignment_submissions FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(NULL) AND student_id = private.current_user_student_id());

-- Student-Owned Operational Records
DO $$
DECLARE
  stu_tbl text;
BEGIN
  FOREACH stu_tbl IN ARRAY ARRAY[
    'hall_tickets', 'revaluation_requests', 'issued_certificates',
    'fee_allocations', 'fee_payments', 'student_documents', 'document_requests',
    'backlog_registrations', 'hostel_allocations', 'hostel_gate_passes',
    'hostel_feedback', 'transport_allocations', 'placement_applications',
    'scholarship_applications', 'ai_study_sessions', 'exam_seating_allocations'
  ]
  LOOP
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());', 'sa_all_' || stu_tbl, stu_tbl);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR ALL TO authenticated USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id)) WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));', 'school_admin_all_' || stu_tbl, stu_tbl);
  END LOOP;
END $$;

-- Specific read/write policies on student-owned tables
CREATE POLICY student_own_reval ON public.revaluation_requests FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_docs ON public.student_documents FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY faculty_read_docs ON public.student_documents FOR SELECT TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());

CREATE POLICY student_own_doc_reqs ON public.document_requests FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_backlogs ON public.backlog_registrations FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_gate_passes ON public.hostel_gate_passes FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY faculty_select_gate_passes ON public.hostel_gate_passes FOR SELECT TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());

CREATE POLICY student_own_hostel_fb ON public.hostel_feedback FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_placement_apps ON public.placement_applications FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_scholarship_apps ON public.scholarship_applications FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_own_ai_sessions ON public.ai_study_sessions FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id())
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY student_select_hall_tickets ON public.hall_tickets FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY student_select_issued_certs ON public.issued_certificates FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY student_select_fee_allocs ON public.fee_allocations FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY student_select_fee_payments ON public.fee_payments FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND EXISTS (SELECT 1 FROM public.fee_allocations fa WHERE fa.id = fee_allocation_id AND fa.student_id = private.current_user_student_id())
  );
CREATE POLICY student_select_hostel_alloc ON public.hostel_allocations FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY student_select_transport_alloc ON public.transport_allocations FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY student_select_seating ON public.exam_seating_allocations FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());
CREATE POLICY faculty_select_seating ON public.exam_seating_allocations FOR SELECT TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());

-- Invigilation, Mentors, Admissions, Feedback, Helpdesk, Library Issues, Events
CREATE POLICY sa_all_invigilation ON public.invigilation_duties FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_invigilation ON public.invigilation_duties FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_select_invigilation ON public.invigilation_duties FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND faculty_id = private.current_user_faculty_id());

CREATE POLICY sa_all_mentor_groups ON public.mentor_groups FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_mentor_groups ON public.mentor_groups FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_mentor_groups ON public.mentor_groups FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND faculty_id = private.current_user_faculty_id())
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND faculty_id = private.current_user_faculty_id());
CREATE POLICY student_select_mentor_groups ON public.mentor_groups FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND student_id = private.current_user_student_id());

CREATE POLICY sa_all_mentor_meetings ON public.mentor_meetings FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_mentor_meetings ON public.mentor_meetings FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_mentor_meetings ON public.mentor_meetings FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id())
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id());
CREATE POLICY student_select_mentor_meetings ON public.mentor_meetings FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(school_id)
    AND EXISTS (SELECT 1 FROM public.mentor_groups mg WHERE mg.id = mentor_group_id AND mg.student_id = private.current_user_student_id())
  );

CREATE POLICY sa_all_admissions ON public.admission_applications FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_admissions ON public.admission_applications FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));

CREATE POLICY sa_all_feedback_responses ON public.feedback_responses FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_feedback_responses ON public.feedback_responses FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));

CREATE POLICY sa_all_helpdesk ON public.helpdesk_tickets FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_helpdesk ON public.helpdesk_tickets FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY users_own_helpdesk ON public.helpdesk_tickets FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND requester_profile_id = (SELECT auth.uid()))
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND requester_profile_id = (SELECT auth.uid()) AND school_id = private.current_user_school_id());

CREATE POLICY sa_all_library_issues ON public.library_issues FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_library_issues ON public.library_issues FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY users_own_library_issues ON public.library_issues FOR SELECT TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND borrower_profile_id = (SELECT auth.uid()));

CREATE POLICY sa_all_event_regs ON public.event_registrations FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_event_regs ON public.event_registrations FOR ALL TO authenticated
  USING (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY users_own_event_regs ON public.event_registrations FOR ALL TO authenticated
  USING (NOT private.is_blocked_by_maintenance(school_id) AND profile_id = (SELECT auth.uid()))
  WITH CHECK (NOT private.is_blocked_by_maintenance(school_id) AND profile_id = (SELECT auth.uid()));

-- Announcements, Notifications, Reads, Device Tokens
CREATE POLICY sa_all_announcements ON public.announcements FOR ALL TO authenticated
  USING (private.is_super_admin()) WITH CHECK (private.is_super_admin());
CREATE POLICY school_admin_all_announcements ON public.announcements FOR ALL TO authenticated
  USING (school_id IS NOT NULL AND private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id))
  WITH CHECK (school_id IS NOT NULL AND private.is_school_admin(school_id) AND NOT private.is_blocked_by_maintenance(school_id));
CREATE POLICY faculty_manage_announcements ON public.announcements FOR ALL TO authenticated
  USING (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id() AND target_scope IN ('class', 'section', 'students'))
  WITH CHECK (private.current_user_role() = 'faculty' AND NOT private.is_blocked_by_maintenance(school_id) AND school_id = private.current_user_school_id() AND target_scope IN ('class', 'section', 'students'));
CREATE POLICY members_select_announcements ON public.announcements FOR SELECT TO authenticated
  USING (
    NOT private.is_blocked_by_maintenance(NULL)
    AND (school_id IS NULL OR school_id = private.current_user_school_id())
  );

CREATE POLICY users_manage_own_ann_reads ON public.announcement_reads FOR ALL TO authenticated
  USING (profile_id = (SELECT auth.uid())) WITH CHECK (profile_id = (SELECT auth.uid()));

CREATE POLICY users_manage_own_notifications ON public.notifications FOR ALL TO authenticated
  USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()));

CREATE POLICY users_manage_own_device_tokens ON public.device_tokens FOR ALL TO authenticated
  USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()));

-- =============================================================================
-- 7. STORAGE OBJECTS POLICIES (SINGLE-COLLEGE -> SCHOOL SCOPING)
-- =============================================================================
CREATE POLICY catalyst_logos_public_read ON storage.objects
  FOR SELECT TO anon, authenticated
  USING (bucket_id = 'college-logos');

CREATE POLICY catalyst_logos_admin_write ON storage.objects
  FOR ALL TO authenticated
  USING (
    bucket_id = 'college-logos'
    AND (
      private.is_super_admin()
      OR (
        private.is_school_admin(private.current_user_school_id())
        AND NOT private.is_blocked_by_maintenance(private.current_user_school_id())
        AND (storage.foldername(name))[1] = private.current_user_school_id()::text
      )
    )
  )
  WITH CHECK (
    bucket_id = 'college-logos'
    AND (
      private.is_super_admin()
      OR (
        private.is_school_admin(private.current_user_school_id())
        AND NOT private.is_blocked_by_maintenance(private.current_user_school_id())
        AND (storage.foldername(name))[1] = private.current_user_school_id()::text
      )
    )
  );

CREATE POLICY catalyst_storage_select ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id = 'college-logos'
    OR private.is_super_admin()
    OR (
      NOT private.is_blocked_by_maintenance(private.current_user_school_id())
      AND (
        (storage.foldername(name))[1] = private.current_user_school_id()::text
        OR bucket_id IN ('study-materials', 'model-papers', 'assignments')
      )
    )
  );

CREATE POLICY catalyst_storage_insert ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    private.is_super_admin()
    OR (
      NOT private.is_blocked_by_maintenance(private.current_user_school_id())
      AND (storage.foldername(name))[1] = private.current_user_school_id()::text
      AND (
        bucket_id IN ('profile-photos', 'student-documents', 'assignments')
        OR private.current_user_role() IN ('school_admin', 'faculty')
      )
    )
  );

CREATE POLICY catalyst_storage_update ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    private.is_super_admin()
    OR (
      NOT private.is_blocked_by_maintenance(private.current_user_school_id())
      AND (storage.foldername(name))[1] = private.current_user_school_id()::text
      AND private.current_user_role() IN ('school_admin', 'faculty')
    )
  )
  WITH CHECK (
    private.is_super_admin()
    OR (
      NOT private.is_blocked_by_maintenance(private.current_user_school_id())
      AND (storage.foldername(name))[1] = private.current_user_school_id()::text
      AND private.current_user_role() IN ('school_admin', 'faculty')
    )
  );

CREATE POLICY catalyst_storage_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    private.is_super_admin()
    OR (
      NOT private.is_blocked_by_maintenance(private.current_user_school_id())
      AND (storage.foldername(name))[1] = private.current_user_school_id()::text
      AND private.current_user_role() IN ('school_admin', 'faculty')
    )
  );
