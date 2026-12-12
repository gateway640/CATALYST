-- Catalyst Phase 1 Advisor & Realtime Fixes

-- 1. Drop public SECURITY DEFINER RPC (moved to Edge Function boot-status)
DROP FUNCTION IF EXISTS public.get_boot_status();

-- 2. Index foreign key on platform_settings
CREATE INDEX IF NOT EXISTS idx_platform_settings_updated_by
  ON public.platform_settings (updated_by)
  WHERE updated_by IS NOT NULL;

-- 3. Eliminate multiple permissive SELECT policies on public.admins
DROP POLICY IF EXISTS admins_manage_super_admin ON public.admins;

CREATE POLICY admins_insert_super_admin
  ON public.admins FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY admins_update_super_admin
  ON public.admins FOR UPDATE
  TO authenticated
  USING ((SELECT private.is_super_admin()))
  WITH CHECK ((SELECT private.is_super_admin()));

CREATE POLICY admins_delete_super_admin
  ON public.admins FOR DELETE
  TO authenticated
  USING ((SELECT private.is_super_admin()));

-- 4. Allow own-college SELECT on college_settings so Realtime delivers maintenance_enabled=true broadcasts
-- (All operational tables and mutations remain strictly blocked by is_blocked_by_maintenance)
DROP POLICY IF EXISTS college_settings_select_policy ON public.college_settings;

CREATE POLICY college_settings_select_policy
  ON public.college_settings FOR SELECT
  TO authenticated
  USING (
    (SELECT private.is_super_admin())
    OR college_id = (SELECT private.current_user_college_id())
  );
