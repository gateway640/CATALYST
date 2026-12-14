import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface ImportRow {
  full_name: string;
  email?: string;
  phone?: string;
  pin_number?: string;
  employee_id?: string;
  department_code?: string;
  designation?: string;
  parent_name?: string;
  parent_phone?: string;
}

interface BulkImportPayload {
  target_type: "student" | "faculty";
  school_id?: string;
  section_id?: string;
  academic_year_id?: string;
  file_name?: string;
  rows: ImportRow[];
}

function generateTempPassword(): string {
  const bytes = new Uint8Array(9);
  crypto.getRandomValues(bytes);
  const token = Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("").slice(0, 10);
  return `Cat@${token}`;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return errorResponse("Method not allowed", 405);

  try {
    const adminClient = createAdminClient();
    const { caller, error: authErr } = await authenticateCaller(req, adminClient);
    if (authErr || !caller) return authErr!;

    if (caller.role !== "super_admin" && caller.role !== "school_admin") {
      return errorResponse("Only School Admin or Super Admin can run bulk import", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as BulkImportPayload;
    const schoolId = (body.school_id ?? caller.school_id ?? "").trim();
    if (!schoolId) return errorResponse("school_id is required", 400, "INVALID_INPUT");
    if (caller.role === "school_admin" && caller.school_id !== schoolId) {
      return errorResponse("Cannot import into another school", 403, "FORBIDDEN");
    }
    if (!Array.isArray(body.rows) || body.rows.length === 0) {
      return errorResponse("rows array must be non-empty", 400, "INVALID_INPUT");
    }
    if (body.rows.length > 500) {
      return errorResponse("Max 500 rows per import batch", 400, "BATCH_TOO_LARGE");
    }

    const [{ data: school }, { data: inst }] = await Promise.all([
      adminClient
        .from("schools")
        .select("id, code, status, maintenance_enabled, deleted_at, max_students, max_faculty")
        .eq("id", schoolId)
        .maybeSingle(),
      adminClient.from("institution").select("short_code").eq("id", 1).maybeSingle(),
    ]);

    if (!school || school.deleted_at !== null || school.status !== "active") {
      return errorResponse("School not found or inactive", 404, "SCHOOL_INACTIVE");
    }
    if (caller.role !== "super_admin" && school.maintenance_enabled) {
      return errorResponse("School is in maintenance mode", 403, "MAINTENANCE_BLOCKED");
    }

    const instDomain = (inst?.short_code ?? "catalyst").toLowerCase().replace(/[^a-z0-9]/g, "");
    const { data: depts } = await adminClient
      .from("departments")
      .select("id, code")
      .eq("school_id", schoolId);
    const deptMap = new Map<string, string>(
      (depts ?? []).map((d: any) => [String(d.code).toUpperCase(), d.id]),
    );

    const errors: Array<{ row: number; identifier: string; reason: string }> = [];
    for (let i = 0; i < body.rows.length; i++) {
      const r = body.rows[i];
      if (!r.full_name?.trim()) {
        errors.push({ row: i + 1, identifier: r.pin_number || r.email || `Row ${i + 1}`, reason: "Missing full_name" });
      } else if (body.target_type === "student" && !r.pin_number?.trim()) {
        errors.push({ row: i + 1, identifier: r.full_name, reason: "Missing pin_number" });
      } else if (body.target_type === "faculty" && (!r.employee_id?.trim() || !r.email?.includes("@"))) {
        errors.push({ row: i + 1, identifier: r.full_name, reason: "Missing employee_id or valid email" });
      }
    }

    const { data: importJob, error: jobErr } = await adminClient
      .from("import_jobs")
      .insert({
        school_id: schoolId,
        target_type: body.target_type,
        file_name: body.file_name ?? "bulk_import.csv",
        total_rows: body.rows.length,
        status: "processing",
        created_by: caller.id,
      })
      .select("id")
      .single();

    if (jobErr || !importJob) {
      return errorResponse("Failed to create import job record", 500);
    }

    let successCount = 0;
    const createdCredentials: Array<{ identifier: string; full_name: string; temporary_password: string }> = [];

    for (let i = 0; i < body.rows.length; i++) {
      const row = body.rows[i];
      if (errors.some((e) => e.row === i + 1)) continue;

      let createdUid: string | null = null;
      try {
        const tempPassword = generateTempPassword();
        if (body.target_type === "faculty") {
          const empId = row.employee_id!.trim().toUpperCase();
          const email = row.email!.trim().toLowerCase();
          let deptId = row.department_code ? deptMap.get(row.department_code.trim().toUpperCase()) : undefined;
          if (!deptId && depts && depts.length > 0) deptId = depts[0].id;
          if (!deptId) throw new Error("Create at least one department in this school first");

          const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
            email,
            password: tempPassword,
            email_confirm: true,
            app_metadata: { role: "faculty", school_id: schoolId },
            user_metadata: { full_name: row.full_name.trim() },
          });
          if (authCreateErr || !authData.user) throw new Error(authCreateErr?.message ?? "Auth user creation failed");
          createdUid = authData.user.id;

          const { error: profErr } = await adminClient.from("profiles").insert({
            id: createdUid,
            school_id: schoolId,
            role: "faculty",
            full_name: row.full_name.trim(),
            email,
            phone: row.phone?.trim() || null,
            status: "invited",
            must_change_password: true,
          });
          if (profErr) throw new Error(profErr.message);

          const { data: facRow, error: facErr } = await adminClient
            .from("faculty")
            .insert({
              profile_id: createdUid,
              school_id: schoolId,
              department_id: deptId,
              employee_id: empId,
              designation: row.designation?.trim() || "Assistant Professor",
            })
            .select("id")
            .single();
          if (facErr || !facRow) throw new Error(facErr?.message ?? "Faculty insert failed");

          await adminClient.from("faculty_permissions").insert({
            faculty_id: facRow.id,
            school_id: schoolId,
          });

          createdCredentials.push({ identifier: email, full_name: row.full_name.trim(), temporary_password: tempPassword });
          successCount++;
        } else {
          const cleanPin = row.pin_number!.trim().toUpperCase();
          const syntheticEmail = `${cleanPin.toLowerCase()}@student.${instDomain}.catalyst.local`;

          const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
            email: syntheticEmail,
            password: tempPassword,
            email_confirm: true,
            app_metadata: { role: "student", school_id: schoolId },
            user_metadata: { full_name: row.full_name.trim(), pin_number: cleanPin },
          });
          if (authCreateErr || !authData.user) throw new Error(authCreateErr?.message ?? "Auth user creation failed");
          createdUid = authData.user.id;

          const { error: profErr } = await adminClient.from("profiles").insert({
            id: createdUid,
            school_id: schoolId,
            role: "student",
            full_name: row.full_name.trim(),
            email: syntheticEmail,
            phone: row.phone?.trim() || null,
            status: "invited",
            must_change_password: true,
          });
          if (profErr) throw new Error(profErr.message);

          const { data: stuRow, error: stuErr } = await adminClient
            .from("students")
            .insert({
              profile_id: createdUid,
              school_id: schoolId,
              pin_number: cleanPin,
              parent_name: row.parent_name?.trim() || null,
              parent_phone: row.parent_phone?.trim() || null,
            })
            .select("id")
            .single();
          if (stuErr || !stuRow) throw new Error(stuErr?.message ?? "Student insert failed");

          if (body.section_id && body.academic_year_id) {
            await adminClient.from("class_enrollments").insert({
              student_id: stuRow.id,
              section_id: body.section_id,
              academic_year_id: body.academic_year_id,
              school_id: schoolId,
              status: "active",
            });
          }

          createdCredentials.push({ identifier: cleanPin, full_name: row.full_name.trim(), temporary_password: tempPassword });
          successCount++;
        }
      } catch (err) {
        if (createdUid) {
          await adminClient.auth.admin.deleteUser(createdUid);
        }
        errors.push({
          row: i + 1,
          identifier: row.email || row.pin_number || row.full_name,
          reason: err instanceof Error ? err.message : "Unknown error",
        });
      }
    }

    const errorCount = errors.length;
    const finalStatus = errorCount === 0 ? "completed" : successCount > 0 ? "partial" : "failed";

    await adminClient
      .from("import_jobs")
      .update({
        status: finalStatus,
        success_rows: successCount,
        error_rows: errorCount,
        errors_json: errors,
        updated_at: new Date().toISOString(),
      })
      .eq("id", importJob.id);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      school_id: schoolId,
      action: "BULK_IMPORT",
      entity: body.target_type === "faculty" ? "faculty" : "students",
      entity_id: importJob.id,
      after_json: { total: body.rows.length, success: successCount, errors: errorCount },
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({
      job_id: importJob.id,
      status: finalStatus,
      total: body.rows.length,
      success: successCount,
      errors: errorCount,
      error_details: errors,
      credentials: createdCredentials,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
