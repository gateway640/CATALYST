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
  college_id: string;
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
      return errorResponse("Only Super Admin can impersonate a college", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as ImpersonatePayload;
    const collegeId = (body.college_id ?? "").trim();
    if (!collegeId || (body.action !== "start" && body.action !== "stop")) {
      return errorResponse("college_id and action (start|stop) are required", 400);
    }

    const { data: college } = await adminClient
      .from("colleges")
      .select("id, name, code, contact_email, contact_phone, pin_length, attendance_threshold_pct")
      .eq("id", collegeId)
      .is("deleted_at", null)
      .maybeSingle();

    if (!college) {
      return errorResponse("College not found", 404);
    }

    const { data: settings } = await adminClient
      .from("college_settings")
      .select("*")
      .eq("college_id", collegeId)
      .maybeSingle();

    const { data: admins } = await adminClient
      .from("profiles")
      .select("id, full_name, email, status, last_login_at")
      .eq("college_id", collegeId)
      .eq("role", "college_admin")
      .is("deleted_at", null);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      college_id: collegeId,
      action: body.action === "start" ? "IMPERSONATE_START" : "IMPERSONATE_STOP",
      entity: "colleges",
      entity_id: collegeId,
      after_json: {
        mode: "read_only",
        reason: body.reason?.trim() || "Support inspection",
      },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({
      read_only: true,
      college,
      college_settings: settings,
      admins: admins ?? [],
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
