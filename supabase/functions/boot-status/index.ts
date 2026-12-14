import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { corsHeaders, createAdminClient, errorResponse, jsonResponse } from "../_shared/edge_utils.ts";

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const adminClient = createAdminClient();

    const [{ data: institution }, { data: instSettings }, { count: saCount }] = await Promise.all([
      adminClient
        .from("institution")
        .select("id, name, short_code, logo_path, address, contact_email, contact_phone, website, timezone, branding_json, pin_length, pin_format_hint, bootstrapped_at")
        .eq("id", 1)
        .maybeSingle(),
      adminClient
        .from("institution_settings")
        .select("maintenance_enabled, maintenance_message, maintenance_ends_at, min_app_version, platform_announcement, attendance_threshold_pct, attendance_edit_window_hours, allow_school_policy_overrides, require_super_admin_result_approval, cross_school_approval_mode, visibility_controls_json")
        .eq("id", 1)
        .maybeSingle(),
      adminClient
        .from("profiles")
        .select("id", { count: "exact", head: true })
        .eq("role", "super_admin")
        .is("deleted_at", null),
    ]);

    let callerProfile: Record<string, unknown> | null = null;
    let callerSchool: Record<string, unknown> | null = null;

    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "").trim();
    if (token && token !== Deno.env.get("SUPABASE_ANON_KEY")) {
      const { data: userData } = await adminClient.auth.getUser(token);
      if (userData?.user) {
        const { data: prof } = await adminClient
          .from("profiles")
          .select("id, role, school_id, status, deleted_at, full_name, email, phone, avatar_path, must_change_password, consent_accepted_at")
          .eq("id", userData.user.id)
          .maybeSingle();

        if (prof) {
          callerProfile = prof;
          if (prof.school_id) {
            const { data: sch } = await adminClient
              .from("schools")
              .select("*")
              .eq("id", prof.school_id)
              .maybeSingle();
            callerSchool = sch;
          }
        }
      }
    }

    const isSuperAdmin = callerProfile?.role === "super_admin";
    const globalMaint = Boolean(instSettings?.maintenance_enabled);
    const schoolMaint = Boolean(callerSchool?.maintenance_enabled);
    const schoolSuspended = callerSchool != null &&
      (callerSchool.status !== "active" || callerSchool.deleted_at !== null);

    let maintenanceActive = false;
    let maintenanceScope: string | null = null;
    let maintenanceMessage: string | null = null;
    let maintenanceEndsAt: string | null = null;

    if (!isSuperAdmin && (globalMaint || schoolMaint || schoolSuspended)) {
      maintenanceActive = true;
      if (globalMaint) {
        maintenanceScope = "college";
        maintenanceMessage = String(
          instSettings?.maintenance_message ??
            "Institution portal is undergoing scheduled maintenance.",
        );
        maintenanceEndsAt = (instSettings?.maintenance_ends_at as string | null) ?? null;
      } else if (schoolSuspended) {
        maintenanceScope = "suspended";
        maintenanceMessage = `Portal access for ${callerSchool?.name ?? "your school"} has been temporarily suspended. Contact the Chairperson / Principal office.`;
      } else {
        maintenanceScope = "school";
        maintenanceMessage = String(
          callerSchool?.maintenance_message ??
            "Your school portal is undergoing scheduled maintenance.",
        );
        maintenanceEndsAt = (callerSchool?.maintenance_ends_at as string | null) ?? null;
      }
    }

    return jsonResponse({
      bootstrapped: (saCount ?? 0) > 0,
      institution: institution ?? {
        id: 1,
        name: "Catalyst University",
        short_code: "CAT",
        pin_length: 10,
      },
      institution_settings: instSettings ?? {
        maintenance_enabled: false,
        attendance_threshold_pct: 75,
        attendance_edit_window_hours: 24,
        allow_school_policy_overrides: false,
        require_super_admin_result_approval: false,
        cross_school_approval_mode: "either_or_super",
        visibility_controls_json: {
          modules: {},
          role_hidden: { student: [], faculty: [], school_admin: [] },
          feature_switches: {},
        },
      },
      caller_profile: callerProfile,
      caller_school: callerSchool,
      maintenance_active: maintenanceActive,
      maintenance_scope: maintenanceScope,
      maintenance_message: maintenanceMessage,
      maintenance_ends_at: maintenanceEndsAt,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Failed to inspect boot status", 500);
  }
});
