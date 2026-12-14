import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return errorResponse("Method not allowed", 405);

  const adminClient = createAdminClient();
  let createdUserId: string | null = null;

  try {
    const { caller, error: authErr } = await authenticateCaller(req, adminClient);
    if (authErr || !caller) return authErr!;

    const body = await req.json();
    const role = String(body.role ?? "").trim();
    const schoolId = String(body.school_id ?? caller.school_id ?? "").trim();
    const fullName = String(body.full_name ?? "").trim();
    const phone = body.phone ? String(body.phone).trim() : null;
    const tempPassword = String(body.temporary_password ?? "");

    if (!["school_admin", "faculty", "student"].includes(role)) {
      return errorResponse("Invalid role (must be school_admin, faculty, or student)", 400, "INVALID_ROLE");
    }
    if (!schoolId || fullName.length < 2 || tempPassword.length < 8) {
      return errorResponse("school_id, full_name, and 8+ char temporary_password are required", 400, "INVALID_INPUT");
    }

    if (caller.role === "super_admin") {
      // Super Admin can provision in any active school
    } else if (caller.role === "school_admin") {
      if (role === "school_admin" || caller.school_id !== schoolId) {
        return errorResponse("School Admin can only provision faculty or students in own school", 403, "FORBIDDEN");
      }
    } else {
      return errorResponse("Insufficient privilege", 403, "FORBIDDEN");
    }

    const { data: school } = await adminClient
      .from("schools")
      .select("id, code, status, maintenance_enabled, deleted_at, max_students, max_faculty")
      .eq("id", schoolId)
      .maybeSingle();

    if (!school || school.deleted_at !== null || school.status !== "active") {
      return errorResponse("Target school not found or suspended", 404, "SCHOOL_INACTIVE");
    }
    if (caller.role !== "super_admin" && school.maintenance_enabled) {
      return errorResponse("School is currently in maintenance mode", 403, "MAINTENANCE_BLOCKED");
    }

    const { data: inst } = await adminClient
      .from("institution")
      .select("short_code")
      .eq("id", 1)
      .maybeSingle();
    const instDomain = (inst?.short_code ?? "catalyst").toLowerCase().replace(/[^a-z0-9]/g, "");

    let authEmail = "";
    let cleanPin = "";
    let empId = "";
    let deptId: string | null = body.department_id ? String(body.department_id).trim() : null;

    if (role === "student") {
      cleanPin = String(body.pin_number ?? "").trim().toUpperCase();
      if (!cleanPin) return errorResponse("pin_number is required for students", 400, "INVALID_INPUT");

      if (school.max_students && school.max_students > 0) {
        const { count } = await adminClient
          .from("students")
          .select("id", { count: "exact", head: true })
          .eq("school_id", schoolId)
          .eq("is_active", true);
        if ((count ?? 0) >= school.max_students) {
          return errorResponse(`School student quota (${school.max_students}) reached`, 400, "QUOTA_EXCEEDED");
        }
      }

      const { data: existingPin } = await adminClient
        .from("students")
        .select("id")
        .ilike("pin_number", cleanPin)
        .maybeSingle();
      if (existingPin) {
        return errorResponse(`PIN ${cleanPin} is already registered in this college`, 409, "DUPLICATE_PIN");
      }

      authEmail = `${cleanPin.toLowerCase()}@student.${instDomain}.catalyst.local`;
    } else if (role === "faculty") {
      authEmail = String(body.email ?? "").trim().toLowerCase();
      empId = String(body.employee_id ?? "").trim().toUpperCase();
      if (!authEmail.includes("@") || !empId) {
        return errorResponse("email and employee_id are required for faculty", 400, "INVALID_INPUT");
      }

      if (school.max_faculty && school.max_faculty > 0) {
        const { count } = await adminClient
          .from("faculty")
          .select("id", { count: "exact", head: true })
          .eq("school_id", schoolId)
          .eq("is_active", true);
        if ((count ?? 0) >= school.max_faculty) {
          return errorResponse(`School faculty quota (${school.max_faculty}) reached`, 400, "QUOTA_EXCEEDED");
        }
      }

      if (!deptId) {
        const { data: firstDept } = await adminClient
          .from("departments")
          .select("id")
          .eq("school_id", schoolId)
          .limit(1)
          .maybeSingle();
        deptId = firstDept?.id ?? null;
      }
      if (!deptId) {
        return errorResponse("Create at least one department in this school first", 400, "NO_DEPARTMENT");
      }
    } else {
      authEmail = String(body.email ?? "").trim().toLowerCase();
      if (!authEmail.includes("@")) return errorResponse("email is required", 400, "INVALID_INPUT");
    }

    const { data: authData, error: createErr } = await adminClient.auth.admin.createUser({
      email: authEmail,
      password: tempPassword,
      email_confirm: true,
      app_metadata: { role, school_id: schoolId },
      user_metadata: { full_name: fullName, ...(cleanPin ? { pin_number: cleanPin } : {}) },
    });
    if (createErr || !authData.user) {
      throw new Error(createErr?.message ?? "Failed to create auth user");
    }
    createdUserId = authData.user.id;

    const { error: profErr } = await adminClient.from("profiles").insert({
      id: createdUserId,
      role,
      school_id: schoolId,
      full_name: fullName,
      email: authEmail,
      phone,
      status: "invited",
      must_change_password: true,
    });
    if (profErr) throw new Error(profErr.message);

    let roleRecordId = createdUserId;
    if (role === "school_admin") {
      if (body.replace_existing === true) {
        await adminClient.from("admins").update({ is_primary: false }).eq("school_id", schoolId);
      }
      const { error: admErr } = await adminClient.from("admins").insert({
        id: createdUserId,
        school_id: schoolId,
        designation: body.designation ? String(body.designation).trim() : "School Administrator",
        is_primary: Boolean(body.replace_existing) || true,
      });
      if (admErr) throw new Error(admErr.message);
    } else if (role === "faculty") {
      const { data: facRow, error: facErr } = await adminClient
        .from("faculty")
        .insert({
          profile_id: createdUserId,
          school_id: schoolId,
          department_id: deptId,
          employee_id: empId,
          designation: body.designation ? String(body.designation).trim() : "Assistant Professor",
          qualification: body.qualification ? String(body.qualification).trim() : null,
        })
        .select("id")
        .single();
      if (facErr || !facRow) throw new Error(facErr?.message ?? "Faculty insert failed");
      roleRecordId = facRow.id;

      await adminClient.from("faculty_permissions").insert({
        faculty_id: facRow.id,
        school_id: schoolId,
        is_hod: Boolean(body.is_hod),
        is_exam_controller: Boolean(body.is_exam_controller),
      });
    } else if (role === "student") {
      const { data: stuRow, error: stuErr } = await adminClient
        .from("students")
        .insert({
          profile_id: createdUserId,
          school_id: schoolId,
          pin_number: cleanPin,
          admission_number: body.admission_number ? String(body.admission_number).trim() : null,
          parent_name: body.parent_name ? String(body.parent_name).trim() : null,
          parent_phone: body.parent_phone ? String(body.parent_phone).trim() : null,
        })
        .select("id")
        .single();
      if (stuErr || !stuRow) throw new Error(stuErr?.message ?? "Student insert failed");
      roleRecordId = stuRow.id;

      if (body.section_id && body.academic_year_id) {
        await adminClient.from("class_enrollments").insert({
          student_id: stuRow.id,
          section_id: body.section_id,
          academic_year_id: body.academic_year_id,
          school_id: schoolId,
          status: "active",
        });
      }
    }

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      school_id: schoolId,
      action: "PROVISION_USER",
      entity: "profiles",
      entity_id: createdUserId,
      after_json: { role, school_id: schoolId, full_name: fullName, email: authEmail },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse(
      {
        user_id: createdUserId,
        role_record_id: roleRecordId,
        role,
        school_id: schoolId,
        login_email: authEmail,
        must_change_password: true,
      },
      201,
    );
  } catch (err) {
    if (createdUserId) {
      await adminClient.auth.admin.deleteUser(createdUserId);
    }
    return errorResponse(err instanceof Error ? err.message : "Internal error", 400);
  }
});
