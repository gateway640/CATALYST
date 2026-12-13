import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace("Bearer ", "").trim();
    const isServiceRole = token === serviceRoleKey;

    if (!isServiceRole) {
      if (!token) {
        return new Response(JSON.stringify({ error: "Missing authorization token" }), {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
      const { data: callerData } = await adminClient.auth.getUser(token);
      if (!callerData.user) {
        return new Response(JSON.stringify({ error: "Unauthorized" }), {
          status: 401,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
      const { data: profile } = await adminClient
        .from("profiles")
        .select("role")
        .eq("id", callerData.user.id)
        .maybeSingle();

      if (profile?.role !== "super_admin") {
        return new Response(JSON.stringify({ error: "Super Admin required" }), {
          status: 403,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        });
      }
    }

    const body = req.method === "POST" ? await req.json().catch(() => ({})) : {};
    const limit = typeof body.limit === "number" ? body.limit : 50;

    const { data: events, error: fetchErr } = await adminClient
      .from("domain_events")
      .select("*")
      .in("status", ["pending", "retry"])
      .order("created_at", { ascending: true })
      .limit(limit);

    if (fetchErr) {
      return new Response(JSON.stringify({ error: fetchErr.message }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    let processed = 0;
    let failed = 0;

    for (const ev of events ?? []) {
      try {
        if (ev.event_type === "attendance.correction_requested" && ev.college_id) {
          const { data: admins } = await adminClient
            .from("profiles")
            .select("id")
            .eq("college_id", ev.college_id)
            .eq("role", "college_admin")
            .is("deleted_at", null);

          for (const adm of admins ?? []) {
            await adminClient.from("notifications").insert({
              college_id: ev.college_id,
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

    return new Response(
      JSON.stringify({ ok: true, processed, failed, scanned: (events ?? []).length }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err instanceof Error ? err.message : "Internal error" }),
      { status: 500, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
