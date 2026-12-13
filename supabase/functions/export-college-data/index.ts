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

    if (caller.role !== "super_admin" && caller.role !== "college_admin") {
      return errorResponse("Only College Admin or Super Admin can export institutional data", 403, "FORBIDDEN");
    }

    const body = await req.json().catch(() => ({}));
    const collegeId = String(body.college_id || caller.college_id || "").trim();
    if (!collegeId) {
      return errorResponse("college_id is required", 400);
    }
    if (caller.role === "college_admin" && caller.college_id !== collegeId) {
      return errorResponse("Cannot export another college's data", 403, "FORBIDDEN");
    }

    const [
      { data: college },
      { data: departments },
      { data: programs },
      { data: subjects },
      { data: faculty },
      { data: students },
      { data: exams },
    ] = await Promise.all([
      adminClient.from("colleges").select("*").eq("id", collegeId).single(),
      adminClient.from("departments").select("*").eq("college_id", collegeId),
      adminClient.from("programs").select("*").eq("college_id", collegeId),
      adminClient.from("subjects").select("*").eq("college_id", collegeId),
      adminClient.from("faculty").select("*, profiles(full_name, email, phone)").eq("college_id", collegeId),
      adminClient.from("students").select("*, profiles(full_name, email, phone)").eq("college_id", collegeId),
      adminClient.from("exams").select("*").eq("college_id", collegeId),
    ]);

    await adminClient.from("audit_logs").insert({
      actor_id: caller.id,
      actor_role: caller.role,
      college_id: collegeId,
      action: "EXPORT_COLLEGE_DATA",
      entity: "colleges",
      entity_id: collegeId,
      ip_address: getClientIp(req),
      user_agent: req.headers.get("user-agent"),
    });

    return jsonResponse({
      exported_at: new Date().toISOString(),
      college,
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
