import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface ImportRow {
  full_name: string;
  email?: string;
  pin_number?: string;
  employee_id?: string;
  department_code?: string;
  designation?: string;
  phone?: string;
  parent_name?: string;
  parent_phone?: string;
}

interface ImportUserPayload {
  college_id?: string;
  target_type: "students" | "faculty";
  dry_run?: boolean;
  section_id?: string;
  academic_year_id?: string;
  rows: ImportRow[];
}

function generateTempPassword(): string {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789";
  const bytes = new Uint8Array(10);
  crypto.getRandomValues(bytes);
  let out = "Cat!";
  for (const b of bytes) out += chars[b % chars.length];
  return out;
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

    if (caller.role !== "super_admin" && caller.role !== "college_admin") {
      return errorResponse("Admin privileges required", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as ImportUserPayload;
    const collegeId = (body.college_id || caller.college_id || "").trim();
    if (!collegeId || !Array.isArray(body.rows)) {
      return errorResponse("college_id and rows[] are required", 400, "INVALID_INPUT");
    }
    if (caller.role === "college_admin" && caller.college_id !== collegeId) {
      return errorResponse("Cannot import into another college", 403, "FORBIDDEN");
    }

    const { data: college } = await adminClient
      .from("colleges")
      .select("id, code")
      .eq("id", collegeId)
      .is("deleted_at", null)
      .maybeSingle();
    if (!college) {
      return errorResponse("College not found", 404, "NOT_FOUND");
    }

    const { data: cs } = await adminClient
      .from("college_settings")
      .select("status, maintenance_enabled, max_students, max_faculty")
      .eq("college_id", collegeId)
      .single();
    if (caller.role !== "super_admin" && (cs?.maintenance_enabled || cs?.status !== "active")) {
      return errorResponse("College is suspended or in maintenance mode", 403, "MAINTENANCE_BLOCKED");
    }

    const { data: depts } = await adminClient
      .from("departments")
      .select("id, code")
      .eq("college_id", collegeId);
    const deptMap = new Map<string, string>();
    depts?.forEach((d) => deptMap.set(d.code.toUpperCase(), d.id));

    const errors: Array<{ row: number; identifier?: string; reason: string }> = [];
    const previewValid: Array<Record<string, unknown>> = [];
    const seenIds = new Set<string>();

    // Pre-validate rows
    for (let i = 0; i < body.rows.length; i++) {
      const r = body.rows[i];
      if (body.target_type === "students") {
        const pin = (r.pin_number ?? "").trim().toUpperCase();
        const name = (r.full_name ?? "").trim();
        if (!pin || !name) {
          errors.push({ row: i + 1, identifier: pin || name, reason: "Missing pin_number or full_name" });
          continue;
        }
        if (seenIds.has(pin)) {
          errors.push({ row: i + 1, identifier: pin, reason: "Duplicate PIN inside CSV batch" });
          continue;
        }
        seenIds.add(pin);
        previewValid.push({ row: i + 1, pin_number: pin, full_name: name });
      } else {
        const emp = (r.employee_id ?? "").trim().toUpperCase();
        const name = (r.full_name ?? "").trim();
        const email = (r.email ?? "").trim().toLowerCase();
        if (!emp || !name || !email.includes("@")) {
          errors.push({ row: i + 1, identifier: emp || email, reason: "Missing employee_id, full_name, or valid email" });
          continue;
        }
        if (seenIds.has(emp)) {
          errors.push({ row: i + 1, identifier: emp, reason: "Duplicate employee_id inside CSV batch" });
          continue;
        }
        seenIds.add(emp);
        previewValid.push({ row: i + 1, employee_id: emp, full_name: name, email });
      }
    }

    if (body.dry_run) {
      return jsonResponse({
        dry_run: true,
        total: body.rows.length,
        valid_count: previewValid.length,
        errors: errors.length,
        error_details: errors,
        preview: previewValid.slice(0, 50),
      });
    }

    const { data: importJob, error: jobErr } = await adminClient
      .from("import_jobs")
      .insert({
        college_id: collegeId,
        created_by: caller.id,
        target_type: body.target_type,
        status: "processing",
        total_rows: body.rows.length,
      })
      .select()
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
          if (!deptId) throw new Error("Create at least one department first");

          const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
            email,
            password: tempPassword,
            email_confirm: true,
            app_metadata: { role: "faculty", college_id: collegeId },
            user_metadata: { full_name: row.full_name.trim() },
          });
          if (authCreateErr || !authData.user) throw new Error(authCreateErr?.message ?? "Auth user creation failed");
          createdUid = authData.user.id;

          const { error: profErr } = await adminClient.from("profiles").insert({
            id: createdUid,
            college_id: collegeId,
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
              college_id: collegeId,
              department_id: deptId,
              employee_id: empId,
              designation: row.designation?.trim() || "Assistant Professor",
            })
            .select("id")
            .single();
          if (facErr || !facRow) throw new Error(facErr?.message ?? "Faculty insert failed");

          await adminClient.from("faculty_permissions").insert({
            faculty_id: facRow.id,
            college_id: collegeId,
          });

          createdCredentials.push({ identifier: email, full_name: row.full_name.trim(), temporary_password: tempPassword });
          successCount++;
        } else {
          const cleanPin = row.pin_number!.trim().toUpperCase();
          const syntheticEmail = `${cleanPin.toLowerCase()}@${college.code.toLowerCase()}.catalyst.app`;

          const { data: authData, error: authCreateErr } = await adminClient.auth.admin.createUser({
            email: syntheticEmail,
            password: tempPassword,
            email_confirm: true,
            app_metadata: { role: "student", college_id: collegeId },
            user_metadata: { full_name: row.full_name.trim(), pin_number: cleanPin },
          });
          if (authCreateErr || !authData.user) throw new Error(authCreateErr?.message ?? "Auth user creation failed");
          createdUid = authData.user.id;

          const { error: profErr } = await adminClient.from("profiles").insert({
            id: createdUid,
            college_id: collegeId,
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
              college_id: collegeId,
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
              college_id: collegeId,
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
