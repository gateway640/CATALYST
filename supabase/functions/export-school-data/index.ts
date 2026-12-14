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

    if (caller.role !== "super_admin" && caller.role !== "school_admin") {
      return errorResponse("Only School Admin or Super Admin can export school data", 403, "FORBIDDEN");
    }

    const body = await req.json().catch(() => ({}));
    const schoolId = String(body.school_id || caller.school_id || "").trim();
    if (!schoolId) {
      return errorResponse("school_id is required", 400);
    }
    if (caller.role === "school_admin" && caller.school_id !== schoolId) {
      return errorResponse("Cannot export another school's data", 403, "FORBIDDEN");
    }

    const [
      { data: school },
      { data: departments },
      { data: programs },
      { data: subjects },
      { data: faculty },
      { data: students },
      { data: exams },
    ] = await Promise.all([
      adminClient.from("schools").select("*").eq("id", schoolId).single(),
      adminClient.from("departments").select("*").eq("school_id", schoolId),
      adminClient.from("programs").select("*").eq("school_id", schoolId),
      adminClient.from("subjects").select("*").eq("school_id", schoolId),
      adminClient.from("faculty").select("*, profiles(full_name, email, phone)").eq("school_id", schoolId),
      adminClient.from("students").select("*, profiles(full_name, email, phone)").eq("school_id", schoolId),
      adminClient.from("exams").select("*").eq("school_id", schoolId),
    ]);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      school_id: schoolId,
      action: "EXPORT_SCHOOL_DATA",
      entity: "schools",
      entity_id: schoolId,
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({
      exported_at: new Date().toISOString(),
      school,
      counts: {
        departments: departments?.length ?? 0,
        programs: programs?.length ?? 0,
        subjects: subjects?.length ?? 0,
        faculty: faculty?.length ?? 0,
        students: students?.length ?? 0,
        exams: exams?.length ?? 0,
      },
      data: { departments, programs, subjects, faculty, students, exams },
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
