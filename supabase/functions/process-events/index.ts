import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  corsHeaders,
  createAdminClient,
  errorResponse,
  jsonResponse,
} from "../_shared/edge_utils.ts";

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const adminClient = createAdminClient();
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace(/^Bearer\s+/i, "").trim();
    const isServiceRole = token === serviceRoleKey;

    if (!isServiceRole) {
      if (!token) return errorResponse("Missing authorization token", 401);
      const { data: callerData } = await adminClient.auth.getUser(token);
      if (!callerData.user) return errorResponse("Unauthorized", 401);
      const { data: profile } = await adminClient
        .from("profiles")
        .select("role")
        .eq("id", callerData.user.id)
        .maybeSingle();
      if (profile?.role !== "super_admin") return errorResponse("Super Admin required", 403);
    }

    const body = req.method === "POST" ? await req.json().catch(() => ({})) : {};
    const limit = typeof body.limit === "number" ? body.limit : 50;

    const { data: events, error: fetchErr } = await adminClient
      .from("domain_events")
      .select("*")
      .in("status", ["pending", "retry"])
      .order("created_at", { ascending: true })
      .limit(limit);

    if (fetchErr) return errorResponse(fetchErr.message, 500);

    let processed = 0;
    let failed = 0;

    for (const ev of events ?? []) {
      try {
        if (ev.event_type === "attendance.correction_requested" && ev.school_id) {
          const { data: admins } = await adminClient
            .from("profiles")
            .select("id")
            .eq("school_id", ev.school_id)
            .eq("role", "school_admin")
            .is("deleted_at", null);

          for (const adm of admins ?? []) {
            await adminClient.from("notifications").insert({
              school_id: ev.school_id,
              user_id: adm.id,
              category: "attendance",
              title: "Attendance correction awaiting approval",
              body: "A faculty member requested an attendance override.",
              data_json: ev.payload_json ?? {},
            });
          }
        }

        await adminClient
          .from("domain_events")
          .update({
            status: "processed",
            processed_at: new Date().toISOString(),
            last_error: null,
          })
          .eq("id", ev.id);

        processed++;
      } catch (err) {
        const nextAttempts = (ev.attempts ?? 0) + 1;
        await adminClient
          .from("domain_events")
          .update({
            attempts: nextAttempts,
            status: nextAttempts >= 3 ? "dead_letter" : "retry",
            next_retry_at: new Date(Date.now() + 5 * 60 * 1000).toISOString(),
            last_error: err instanceof Error ? err.message : String(err),
          })
          .eq("id", ev.id);
        failed++;
      }
    }

    return jsonResponse({ ok: true, processed, failed, scanned: (events ?? []).length });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
