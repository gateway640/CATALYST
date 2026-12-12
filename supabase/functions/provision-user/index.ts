import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface ProvisionPayload {
  role: "college_admin" | "faculty" | "student";
  college_id: string;
  full_name: string;
  email?: string;
  pin?: string;
  phone?: string;
  designation?: string;
  is_primary_admin?: boolean;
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

    const body = (await req.json()) as ProvisionPayload;
    const role = body.role;
    const collegeId = (body.college_id ?? "").trim();
    const fullName = (body.full_name ?? "").trim();
    const tempPassword = body.temporary_password ?? "";

    if (!collegeId || !fullName || tempPassword.length < 8) {
      return errorResponse(
        "college_id, full_name, and temporary_password (min 8 chars) are required",
        400,
        "INVALID_INPUT",
      );
    }

    // Authorization matrix
    if (role === "college_admin") {
      if (caller.role !== "super_admin") {
        return errorResponse("Only Super Admin can provision a College Admin", 403, "FORBIDDEN");
      }
    } else if (role === "faculty" || role === "student") {
      if (
        caller.role !== "super_admin" &&
        !(caller.role === "college_admin" && caller.college_id === collegeId)
      ) {
        return errorResponse("Not authorized to provision users in this college", 403, "FORBIDDEN");
      }
    } else {
      return errorResponse("Invalid target role", 400, "INVALID_ROLE");
    }

    // Verify college exists and fetch code
    const { data: college, error: colErr } = await adminClient
      .from("colleges")
      .select("id, code, deleted_at")
      .eq("id", collegeId)
      .is("deleted_at", null)
      .maybeSingle();

    if (colErr || !college) {
      return errorResponse("Target college not found or deleted", 404, "COLLEGE_NOT_FOUND");
    }

    // Check maintenance if caller is not super_admin
    if (caller.role !== "super_admin") {
      const { data: ps } = await adminClient
        .from("platform_settings")
        .select("maintenance_enabled")
        .eq("id", 1)
        .single();
      const { data: cs } = await adminClient
        .from("college_settings")
        .select("maintenance_enabled, status")
        .eq("college_id", collegeId)
        .single();
      if (ps?.maintenance_enabled || cs?.maintenance_enabled || cs?.status !== "active") {
        return errorResponse("College is suspended or in maintenance mode", 403, "MAINTENANCE_BLOCKED");
      }
    }

    let authEmail = (body.email ?? "").trim().toLowerCase();
    if (role === "student") {
      const pin = (body.pin ?? "").trim().toLowerCase();
      if (!pin) {
        return errorResponse("Student PIN is required", 400, "PIN_REQUIRED");
      }
      authEmail = `${pin}@${college.code}.catalyst.app`;
    } else if (!authEmail || !authEmail.includes("@")) {
      return errorResponse("Valid email is required for staff", 400, "EMAIL_REQUIRED");
    }

    const { data: createdAuth, error: createErr } = await adminClient.auth.admin.createUser({
      email: authEmail,
      password: tempPassword,
      email_confirm: true,
      app_metadata: { role, college_id: collegeId },
      user_metadata: { full_name: fullName },
    });

    if (createErr || !createdAuth.user) {
      return errorResponse(createErr?.message ?? "Failed to create auth user", 400, "AUTH_CREATE_FAILED");
    }

    const userId = createdAuth.user.id;

    const { error: profErr } = await adminClient.from("profiles").insert({
      id: userId,
      role,
      college_id: collegeId,
      full_name: fullName,
      email: authEmail,
      phone: body.phone?.trim() || null,
      status: "invited",
      must_change_password: true,
    });

    if (profErr) {
      await adminClient.auth.admin.deleteUser(userId);
      return errorResponse(profErr.message, 500, "PROFILE_CREATE_FAILED");
    }

    if (role === "college_admin") {
      const { error: admErr } = await adminClient.from("admins").insert({
        id: userId,
        college_id: collegeId,
        designation: body.designation?.trim() || "College Administrator",
        is_primary: body.is_primary_admin ?? false,
      });
      if (admErr) {
        await adminClient.auth.admin.deleteUser(userId);
        return errorResponse(admErr.message, 500, "ADMIN_CREATE_FAILED");
      }
    }

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      college_id: collegeId,
      action: "PROVISION_USER",
      entity: "profiles",
      entity_id: userId,
      after_json: { role, college_id: collegeId, full_name: fullName, email: authEmail },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({
      user_id: userId,
      role,
      college_id: collegeId,
      login_email: authEmail,
      must_change_password: true,
    }, 201);
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
