import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface ImpersonatePayload {
  school_id: string;
  action: "start" | "stop";
  reason?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const adminClient = createAdminClient();
    const { caller, error: authErr } = await authenticateCaller(req, adminClient);
    if (authErr || !caller) return authErr!;

    if (caller.role !== "super_admin") {
      return errorResponse("Only Super Admin can impersonate a school", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as ImpersonatePayload;
    const schoolId = (body.school_id ?? "").trim();
    if (!schoolId || (body.action !== "start" && body.action !== "stop")) {
      return errorResponse("school_id and action (start|stop) are required", 400);
    }

    const { data: school } = await adminClient
      .from("schools")
      .select("*")
      .eq("id", schoolId)
      .is("deleted_at", null)
      .maybeSingle();

    if (!school) {
      return errorResponse("School not found", 404);
    }

    const { data: admins } = await adminClient
      .from("profiles")
      .select("id, full_name, email, status, last_login_at")
      .eq("school_id", schoolId)
      .eq("role", "school_admin")
      .is("deleted_at", null);

    await adminClient.from("impersonation_sessions").insert({
      super_admin_id: caller.id,
      school_id: schoolId,
      target_profile_id: admins?.[0]?.id ?? null,
      reason: body.reason?.trim() || "Chairperson inspection",
      ...(body.action === "stop" ? { ended_at: new Date().toISOString() } : {}),
    });

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      school_id: schoolId,
      action: body.action === "start" ? "IMPERSONATE_START" : "IMPERSONATE_STOP",
      entity: "schools",
      entity_id: schoolId,
      after_json: {
        mode: "read_only",
        reason: body.reason?.trim() || "Support inspection",
      },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({
      read_only: true,
      school,
      admins: admins ?? [],
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
