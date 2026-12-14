import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface CreateSchoolPayload {
  name: string;
  code: string;
  description?: string;
  contact_email?: string;
  contact_phone?: string;
  attendance_threshold_pct?: number;
  omr_enabled?: boolean;
  ai_enabled?: boolean;
  quizzes_enabled?: boolean;
  fees_enabled?: boolean;
  certificates_enabled?: boolean;
  admissions_enabled?: boolean;
  hostel_enabled?: boolean;
  transport_enabled?: boolean;
  library_enabled?: boolean;
  placements_enabled?: boolean;
  allow_policy_overrides?: boolean;
  max_students?: number | null;
  max_faculty?: number | null;
  storage_quota_mb?: number;
  admin_name: string;
  admin_email: string;
  admin_temp_password: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  const adminClient = createAdminClient();
  let createdSchoolId: string | null = null;
  let createdUserId: string | null = null;

  try {
    const { caller, error: authErr } = await authenticateCaller(req, adminClient);
    if (authErr || !caller) return authErr!;

    if (caller.role !== "super_admin") {
      return errorResponse("Only Super Admin can create schools", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as CreateSchoolPayload;
    const name = (body.name ?? "").trim();
    const code = (body.code ?? "").trim().toLowerCase();
    const adminName = (body.admin_name ?? "").trim();
    const adminEmail = (body.admin_email ?? "").trim().toLowerCase();
    const adminPass = body.admin_temp_password ?? "";

    if (name.length < 2 || !/^[a-z0-9]{2,16}$/.test(code)) {
      return errorResponse(
        "Valid school name and 2-16 char lowercase alphanumeric code are required",
        400,
        "INVALID_INPUT",
      );
    }
    if (!adminName || !adminEmail.includes("@") || adminPass.length < 8) {
      return errorResponse(
        "Valid admin_name, admin_email, and 8+ char temporary password are required",
        400,
        "INVALID_INPUT",
      );
    }

    const { data: school, error: schErr } = await adminClient
      .from("schools")
      .insert({
        name,
        code,
        description: body.description?.trim() || null,
        contact_email: body.contact_email?.trim() || null,
        contact_phone: body.contact_phone?.trim() || null,
        attendance_threshold_pct: body.attendance_threshold_pct ?? 75,
        status: "active",
        omr_enabled: body.omr_enabled ?? true,
        ai_enabled: body.ai_enabled ?? true,
        quizzes_enabled: body.quizzes_enabled ?? true,
        fees_enabled: body.fees_enabled ?? true,
        certificates_enabled: body.certificates_enabled ?? true,
        admissions_enabled: body.admissions_enabled ?? true,
        hostel_enabled: body.hostel_enabled ?? true,
        transport_enabled: body.transport_enabled ?? true,
        library_enabled: body.library_enabled ?? true,
        placements_enabled: body.placements_enabled ?? true,
        allow_policy_overrides: body.allow_policy_overrides ?? false,
        max_students: body.max_students ?? null,
        max_faculty: body.max_faculty ?? null,
        storage_quota_mb: body.storage_quota_mb ?? 4096,
      })
      .select("id, name, code")
      .single();

    if (schErr || !school) {
      return errorResponse(schErr?.message ?? "Failed to create school", 400, "SCHOOL_CREATE_FAILED");
    }
    createdSchoolId = school.id;

    const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
      email: adminEmail,
      password: adminPass,
      email_confirm: true,
      app_metadata: { role: "school_admin", school_id: createdSchoolId },
      user_metadata: { full_name: adminName },
    });
    if (authCreateErr || !authData.user) {
      throw new Error(authCreateErr?.message ?? "Failed to create School Admin auth user");
    }
    createdUserId = authData.user.id;

    const { error: profErr } = await adminClient.from("profiles").insert({
      id: createdUserId,
      role: "school_admin",
      school_id: createdSchoolId,
      full_name: adminName,
      email: adminEmail,
      status: "invited",
      must_change_password: true,
    });
    if (profErr) throw new Error(profErr.message);

    const { error: admErr } = await adminClient.from("admins").insert({
      id: createdUserId,
      school_id: createdSchoolId,
      designation: "School Administrator",
      is_primary: true,
    });
    if (admErr) throw new Error(admErr.message);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      school_id: createdSchoolId,
      action: "CREATE_SCHOOL",
      entity: "schools",
      entity_id: createdSchoolId,
      after_json: { name, code, admin_email: adminEmail },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({ school, admin_user_id: createdUserId }, 201);
  } catch (err) {
    if (createdUserId) {
      await adminClient.auth.admin.deleteUser(createdUserId);
    }
    if (createdSchoolId) {
      await adminClient.from("schools").delete().eq("id", createdSchoolId);
    }
    return errorResponse(err instanceof Error ? err.message : "Failed to create school", 500);
  }
});
