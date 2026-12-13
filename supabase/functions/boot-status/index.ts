import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  corsHeaders,
  createAdminClient,
  errorResponse,
  jsonResponse,
} from "../_shared/edge_utils.ts";

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const adminClient = createAdminClient();

    const { data: ps, error: psErr } = await adminClient
      .from("platform_settings")
      .select("maintenance_enabled, maintenance_message, maintenance_ends_at, min_app_version, platform_announcement")
      .eq("id", 1)
      .single();

    if (psErr) {
      return errorResponse("Failed to load platform settings", 500);
    }

    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return jsonResponse({
        authenticated: false,
        global_maintenance: ps.maintenance_enabled,
        global_message: ps.maintenance_message,
        global_ends_at: ps.maintenance_ends_at,
        min_app_version: ps.min_app_version,
        platform_announcement: ps.platform_announcement,
      });
    }

    const token = authHeader.replace("Bearer ", "").trim();
    const { data: userData, error: userErr } = await adminClient.auth.getUser(token);
    if (userErr || !userData.user) {
      return jsonResponse({
        authenticated: false,
        global_maintenance: ps.maintenance_enabled,
        global_message: ps.maintenance_message,
        global_ends_at: ps.maintenance_ends_at,
        min_app_version: ps.min_app_version,
        platform_announcement: ps.platform_announcement,
      });
    }

    const { data: profile } = await adminClient
      .from("profiles")
      .select("id, role, college_id, full_name, status, deleted_at, must_change_password, consent_accepted_at")
      .eq("id", userData.user.id)
      .maybeSingle();

    let collegeSettings: Record<string, unknown> | null = null;
    if (profile?.college_id) {
      const { data: cs } = await adminClient
        .from("college_settings")
        .select("status, plan, omr_enabled, ai_enabled, quizzes_enabled, fees_enabled, certificates_enabled, admissions_enabled, hostel_enabled, transport_enabled, library_enabled, placements_enabled, maintenance_enabled, maintenance_message, maintenance_ends_at")
        .eq("college_id", profile.college_id)
        .maybeSingle();
      collegeSettings = cs;
    }

    return jsonResponse({
      authenticated: true,
      user_id: userData.user.id,
      role: profile?.role ?? null,
      college_id: profile?.college_id ?? null,
      full_name: profile?.full_name ?? null,
      profile_status: profile?.status ?? null,
      is_deleted: profile?.deleted_at != null,
      must_change_password: profile?.must_change_password ?? true,
      consent_accepted: profile?.consent_accepted_at != null,
      global_maintenance: ps.maintenance_enabled,
      global_message: ps.maintenance_message,
      global_ends_at: ps.maintenance_ends_at,
      college_maintenance: (collegeSettings?.maintenance_enabled as boolean) ?? false,
      college_message: (collegeSettings?.maintenance_message as string) ?? null,
      college_ends_at: (collegeSettings?.maintenance_ends_at as string) ?? null,
      college_status: (collegeSettings?.status as string) ?? null,
      college_flags: collegeSettings,
      min_app_version: ps.min_app_version,
      platform_announcement: ps.platform_announcement,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
