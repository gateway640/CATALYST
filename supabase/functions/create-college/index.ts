import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface CreateCollegePayload {
  name: string;
  code: string;
  address?: string;
  contact_email?: string;
  contact_phone?: string;
  pin_length?: number;
  attendance_threshold_pct?: number;
  plan?: "trial" | "starter" | "growth" | "enterprise";
  omr_enabled?: boolean;
  ai_enabled?: boolean;
  quizzes_enabled?: boolean;
  fees_enabled?: boolean;
  certificates_enabled?: boolean;
  max_students?: number;
  max_faculty?: number;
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
  let createdCollegeId: string | null = null;
  let createdUserId: string | null = null;

  try {
    const { caller, error: authErr } = await authenticateCaller(req, adminClient);
    if (authErr || !caller) return authErr!;

    if (caller.role !== "super_admin") {
      return errorResponse("Only Super Admin can create colleges", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as CreateCollegePayload;
    const name = (body.name ?? "").trim();
    const code = (body.code ?? "").trim().toLowerCase();
    const adminName = (body.admin_name ?? "").trim();
    const adminEmail = (body.admin_email ?? "").trim().toLowerCase();
    const adminPass = body.admin_temp_password ?? "";

    if (name.length < 2 || !/^[a-z0-9]{2,16}$/.test(code)) {
      return errorResponse("Valid college name and 2-16 char lowercase alphanumeric code are required", 400, "INVALID_INPUT");
    }
    if (!adminName || !adminEmail.includes("@") || adminPass.length < 8) {
      return errorResponse("Valid admin_name, admin_email, and 8+ char temporary password are required", 400, "INVALID_INPUT");
    }

    const { data: college, error: colErr } = await adminClient
      .from("colleges")
      .insert({
        name,
        code,
        address: body.address?.trim() || null,
        contact_email: body.contact_email?.trim() || null,
        contact_phone: body.contact_phone?.trim() || null,
        pin_length: body.pin_length ?? 10,
        attendance_threshold_pct: body.attendance_threshold_pct ?? 75,
      })
      .select("id, name, code")
      .single();

    if (colErr || !college) {
      return errorResponse(colErr?.message ?? "Failed to create college", 400, "COLLEGE_CREATE_FAILED");
    }
    createdCollegeId = college.id;

    const { error: settingsErr } = await adminClient.from("college_settings").insert({
      college_id: createdCollegeId,
      status: "active",
      plan: body.plan ?? "trial",
      omr_enabled: body.omr_enabled ?? false,
      ai_enabled: body.ai_enabled ?? false,
      quizzes_enabled: body.quizzes_enabled ?? true,
      fees_enabled: body.fees_enabled ?? true,
      certificates_enabled: body.certificates_enabled ?? true,
      max_students: body.max_students ?? 500,
      max_faculty: body.max_faculty ?? 50,
    });
    if (settingsErr) throw new Error(settingsErr.message);

    // Seed default grading scheme & certificate templates
    await adminClient.from("grading_schemes").insert({
      college_id: createdCollegeId,
      name: "Standard 10-Point CGPA",
      is_default: true,
      rules_json: [
        { min: 90, max: 100, grade: "O", points: 10 },
        { min: 80, max: 89.99, grade: "A+", points: 9 },
        { min: 70, max: 79.99, grade: "A", points: 8 },
        { min: 60, max: 69.99, grade: "B+", points: 7 },
        { min: 50, max: 59.99, grade: "B", points: 6 },
        { min: 40, max: 49.99, grade: "C", points: 5 },
        { min: 0, max: 39.99, grade: "F", points: 0 },
      ],
    });

    await adminClient.from("certificate_templates").insert([
      {
        college_id: createdCollegeId,
        name: "Bonafide Student Certificate",
        template_type: "bonafide",
        template_html: "<h1>Bonafide Certificate</h1><p>This certifies that {{student_name}} (PIN: {{pin}}) is a bonafide student of {{college_name}}.</p>",
      },
      {
        college_id: createdCollegeId,
        name: "Course Completion Certificate",
        template_type: "completion",
        template_html: "<h1>Course Completion</h1><p>{{student_name}} (PIN: {{pin}}) has successfully completed the prescribed academic coursework at {{college_name}}.</p>",
      },
    ]);

    const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
      email: adminEmail,
      password: adminPass,
      email_confirm: true,
      app_metadata: { role: "college_admin", college_id: createdCollegeId },
      user_metadata: { full_name: adminName },
    });
    if (authCreateErr || !authData.user) {
      throw new Error(authCreateErr?.message ?? "Failed to create admin auth user");
    }
    createdUserId = authData.user.id;

    const { error: profErr } = await adminClient.from("profiles").insert({
      id: createdUserId,
      role: "college_admin",
      college_id: createdCollegeId,
      full_name: adminName,
      email: adminEmail,
      status: "invited",
      must_change_password: true,
    });
    if (profErr) throw new Error(profErr.message);

    const { error: admErr } = await adminClient.from("admins").insert({
      id: createdUserId,
      college_id: createdCollegeId,
      designation: "College Administrator",
      is_primary: true,
    });
    if (admErr) throw new Error(admErr.message);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      college_id: createdCollegeId,
      action: "CREATE_COLLEGE",
      entity: "colleges",
      entity_id: createdCollegeId,
      after_json: { name, code, admin_email: adminEmail },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({ college, admin_user_id: createdUserId }, 201);
  } catch (err) {
    if (createdUserId) {
      await adminClient.auth.admin.deleteUser(createdUserId);
    }
    if (createdCollegeId) {
      await adminClient.from("colleges").delete().eq("id", createdCollegeId);
    }
    return errorResponse(err instanceof Error ? err.message : "Failed to create college", 500);
  }
});
