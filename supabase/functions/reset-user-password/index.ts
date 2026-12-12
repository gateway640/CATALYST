import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface ResetPayload {
  target_user_id: string;
  temporary_password: string;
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

    const body = (await req.json()) as ResetPayload;
    const targetUserId = (body.target_user_id ?? "").trim();
    const temporaryPassword = body.temporary_password ?? "";

    if (!targetUserId || temporaryPassword.length < 8) {
      return errorResponse(
        "target_user_id and temporary_password (min 8 chars) are required",
        400,
      );
    }

    const { data: targetProfile } = await adminClient
      .from("profiles")
      .select("id, role, college_id, deleted_at")
      .eq("id", targetUserId)
      .maybeSingle();

    if (!targetProfile || targetProfile.deleted_at !== null) {
      return errorResponse("Target user not found", 404);
    }

    const allowed =
      caller.role === "super_admin" ||
      (caller.role === "college_admin" &&
        caller.college_id === targetProfile.college_id &&
        (targetProfile.role === "faculty" || targetProfile.role === "student"));

    if (!allowed) {
      return errorResponse("Not authorized to reset this user's password", 403, "FORBIDDEN");
    }

    const { error: updAuthErr } = await adminClient.auth.admin.updateUserById(
      targetUserId,
      { password: temporaryPassword },
    );

    if (updAuthErr) {
      return errorResponse(updAuthErr.message, 400);
    }

    await adminClient
      .from("profiles")
      .update({ must_change_password: true })
      .eq("id", targetUserId);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      college_id: targetProfile.college_id,
      action: "RESET_PASSWORD",
      entity: "profiles",
      entity_id: targetUserId,
      after_json: { must_change_password: true },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({ success: true, target_user_id: targetUserId });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
