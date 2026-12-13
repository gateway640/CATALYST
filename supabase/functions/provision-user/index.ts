import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type, x-app-version",
  "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
};

function jsonRes(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function getIp(req: Request): string {
  const fwd = req.headers.get("x-forwarded-for");
  if (fwd) return fwd.split(",")[0].trim();
  return req.headers.get("cf-connecting-ip") ?? "unknown";
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return jsonRes({ error: "Method not allowed" }, 405);

  const admin = createClient(
    Deno.env.get("SUPABASE_URL") ?? "",
    Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
    { auth: { persistSession: false, autoRefreshToken: false } },
  );

  let createdUserId: string | null = null;
  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return jsonRes({ error: "Missing bearer token", code: "UNAUTHORIZED" }, 401);
    }
    const token = authHeader.replace("Bearer ", "").trim();
    const { data: userData, error: userErr } = await admin.auth.getUser(token);
    if (userErr || !userData.user) {
      return jsonRes({ error: "Invalid or expired token", code: "UNAUTHORIZED" }, 401);
    }

    const { data: caller } = await admin
      .from("profiles")
      .select("id, role, college_id, status, deleted_at")
      .eq("id", userData.user.id)
      .maybeSingle();
    if (!caller || caller.deleted_at !== null || caller.status !== "active") {
      return jsonRes({ error: "Account is inactive", code: "FORBIDDEN" }, 403);
    }

    const body = await req.json();
    const role = String(body.role ?? "");
    const collegeId = String(body.college_id ?? caller.college_id ?? "").trim();
    const fullName = String(body.full_name ?? "").trim();
    const tempPassword = String(body.temporary_password ?? "");

    if (!collegeId || !fullName || tempPassword.length < 8) {
      return jsonRes(
        { error: "college_id, full_name, and temporary_password (min 8 chars) are required", code: "INVALID_INPUT" },
        400,
      );
    }

    if (role === "college_admin") {
      if (caller.role !== "super_admin") {
        return jsonRes({ error: "Only Super Admin can provision a College Admin", code: "FORBIDDEN" }, 403);
      }
    } else if (role === "faculty" || role === "student") {
      if (caller.role !== "super_admin" && !(caller.role === "college_admin" && caller.college_id === collegeId)) {
        return jsonRes({ error: "Not authorized to provision users in this college", code: "FORBIDDEN" }, 403);
      }
    } else {
      return jsonRes({ error: "Invalid target role", code: "INVALID_ROLE" }, 400);
    }

    const { data: college } = await admin
      .from("colleges")
      .select("id, code, deleted_at")
      .eq("id", collegeId)
      .is("deleted_at", null)
      .maybeSingle();
    if (!college) return jsonRes({ error: "Target college not found or deleted", code: "COLLEGE_NOT_FOUND" }, 404);

    if (caller.role !== "super_admin") {
      const { data: ps } = await admin.from("platform_settings").select("maintenance_enabled").eq("id", 1).single();
      const { data: cs } = await admin.from("college_settings").select("maintenance_enabled, status").eq("college_id", collegeId).single();
      if (ps?.maintenance_enabled || cs?.maintenance_enabled || cs?.status !== "active") {
        return jsonRes({ error: "College is suspended or in maintenance mode", code: "MAINTENANCE_BLOCKED" }, 403);
      }
    }

    let authEmail = String(body.email ?? "").trim().toLowerCase();
    const cleanPin = String(body.pin ?? "").trim().toUpperCase();
    if (role === "student") {
      if (!cleanPin) return jsonRes({ error: "Student PIN is required", code: "PIN_REQUIRED" }, 400);
      authEmail = `${cleanPin.toLowerCase()}@${college.code}.catalyst.app`;
    } else if (!authEmail || !authEmail.includes("@")) {
      return jsonRes({ error: "Valid email is required for staff", code: "EMAIL_REQUIRED" }, 400);
    }

    const { data: createdAuth, error: createErr } = await admin.auth.admin.createUser({
      email: authEmail,
      password: tempPassword,
      email_confirm: true,
      app_metadata: { role, college_id: collegeId },
      user_metadata: { full_name: fullName },
    });
    if (createErr || !createdAuth.user) {
      return jsonRes({ error: createErr?.message ?? "Failed to create auth user", code: "AUTH_CREATE_FAILED" }, 400);
    }
    createdUserId = createdAuth.user.id;

    const { error: profErr } = await admin.from("profiles").insert({
      id: createdUserId,
      role,
      college_id: collegeId,
      full_name: fullName,
      email: authEmail,
      phone: body.phone ? String(body.phone).trim() : null,
      status: "invited",
      must_change_password: true,
    });
    if (profErr) throw new Error(profErr.message);

    let roleRecordId: string | null = null;
    if (role === "college_admin") {
      const { error: admErr } = await admin.from("admins").insert({
        id: createdUserId,
        college_id: collegeId,
        designation: body.designation ? String(body.designation).trim() : "College Administrator",
        is_primary: Boolean(body.is_primary_admin ?? false),
      });
      if (admErr) throw new Error(admErr.message);
      roleRecordId = createdUserId;
    } else if (role === "faculty") {
      let deptId = body.department_id ? String(body.department_id) : null;
      if (!deptId) {
        const { data: firstDept } = await admin.from("departments").select("id").eq("college_id", collegeId).limit(1).maybeSingle();
        deptId = firstDept?.id ?? null;
      }
      if (!deptId) throw new Error("Create at least one department before adding faculty");
      const empId = String(body.employee_id ?? `EMP-${createdUserId.slice(0, 6)}`).trim().toUpperCase();
      const { data: facRow, error: facErr } = await admin
        .from("faculty")
        .insert({
          profile_id: createdUserId,
          college_id: collegeId,
          department_id: deptId,
          employee_id: empId,
          designation: body.designation ? String(body.designation).trim() : "Assistant Professor",
          qualification: body.qualification ? String(body.qualification).trim() : null,
        })
        .select("id")
        .single();
      if (facErr || !facRow) throw new Error(facErr?.message ?? "Faculty insert failed");
      roleRecordId = facRow.id;
      await admin.from("faculty_permissions").insert({ faculty_id: facRow.id, college_id: collegeId });
    } else if (role === "student") {
      const { data: stuRow, error: stuErr } = await admin
        .from("students")
        .insert({
          profile_id: createdUserId,
          college_id: collegeId,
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
        await admin.from("class_enrollments").insert({
          student_id: stuRow.id,
          section_id: body.section_id,
          academic_year_id: body.academic_year_id,
          college_id: collegeId,
          status: "active",
        });
      }
    }

    await admin.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      college_id: collegeId,
      action: "PROVISION_USER",
      entity: "profiles",
      entity_id: createdUserId,
      after_json: { role, college_id: collegeId, full_name: fullName, email: authEmail },
      ip_address: getIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonRes(
      { user_id: createdUserId, role_record_id: roleRecordId, role, college_id: collegeId, login_email: authEmail, must_change_password: true },
      201,
    );
  } catch (err) {
    if (createdUserId) await admin.auth.admin.deleteUser(createdUserId);
    return jsonRes({ error: err instanceof Error ? err.message : "Internal error" }, 400);
  }
});
