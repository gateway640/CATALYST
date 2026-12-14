import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface BootstrapPayload {
  institution_name: string;
  short_code: string;
  pin_length?: number;
  contact_email?: string;
  contact_phone?: string;
  address?: string;
  full_name: string;
  email: string;
  password: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  const adminClient = createAdminClient();
  let createdUserId: string | null = null;

  try {
    const { count: existingAdmins } = await adminClient
      .from("profiles")
      .select("id", { count: "exact", head: true })
      .eq("role", "super_admin")
      .is("deleted_at", null);

    if ((existingAdmins ?? 0) > 0) {
      return errorResponse(
        "Super Admin setup is already completed for this institution.",
        409,
        "BOOTSTRAP_ALREADY_COMPLETED",
      );
    }

    const body = (await req.json()) as BootstrapPayload;
    const institutionName = (body.institution_name ?? "").trim();
    const shortCode = (body.short_code ?? "").trim().toUpperCase();
    const fullName = (body.full_name ?? "").trim();
    const email = (body.email ?? "").trim().toLowerCase();
    const password = body.password ?? "";
    const pinLength = body.pin_length ?? 10;

    if (institutionName.length < 2 || !/^[A-Za-z0-9]{2,12}$/.test(shortCode)) {
      return errorResponse(
        "Valid institution name and 2-12 char alphanumeric short code are required",
        400,
        "INVALID_INPUT",
      );
    }
    if (fullName.length < 2 || !email.includes("@") || password.length < 8) {
      return errorResponse(
        "Valid admin full_name, email, and password (8+ chars) are required",
        400,
        "INVALID_INPUT",
      );
    }
    if (pinLength < 4 || pinLength > 16) {
      return errorResponse("pin_length must be between 4 and 16", 400, "INVALID_INPUT");
    }

    const { error: instErr } = await adminClient
      .from("institution")
      .upsert({
        id: 1,
        name: institutionName,
        short_code: shortCode,
        pin_length: pinLength,
        contact_email: body.contact_email?.trim() || email,
        contact_phone: body.contact_phone?.trim() || null,
        address: body.address?.trim() || null,
        bootstrapped_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      });
    if (instErr) throw new Error(instErr.message);

    await adminClient.from("institution_settings").upsert({
      id: 1,
      maintenance_enabled: false,
      allow_school_policy_overrides: false,
      require_super_admin_result_approval: false,
      cross_school_approval_mode: "either_or_super",
    });

    const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      app_metadata: { role: "super_admin", school_id: null },
      user_metadata: { full_name: fullName },
    });
    if (authCreateErr || !authData.user) {
      throw new Error(authCreateErr?.message ?? "Failed to create Super Admin auth user");
    }
    createdUserId = authData.user.id;

    const { error: profErr } = await adminClient.from("profiles").insert({
      id: createdUserId,
      role: "super_admin",
      school_id: null,
      full_name: fullName,
      email,
      status: "active",
      must_change_password: false,
      consent_accepted_at: new Date().toISOString(),
    });
    if (profErr) throw new Error(profErr.message);

    await adminClient.from("audit_logs").insert({
      actor_id: createdUserId,
      actor_role: "super_admin",
      school_id: null,
      action: "BOOTSTRAP_SUPER_ADMIN",
      entity: "institution",
      entity_id: "1",
      after_json: {
        institution_name: institutionName,
        short_code: shortCode,
        super_admin_email: email,
      },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse(
      {
        bootstrapped: true,
        user_id: createdUserId,
        email,
        institution: { name: institutionName, short_code: shortCode, pin_length: pinLength },
      },
      201,
    );
  } catch (err) {
    if (createdUserId) {
      await adminClient.auth.admin.deleteUser(createdUserId);
    }
    return errorResponse(err instanceof Error ? err.message : "Bootstrap failed", 500);
  }
});
