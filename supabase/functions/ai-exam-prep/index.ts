import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  jsonResponse,
} from "../_shared/edge_utils.ts";

const DAILY_LIMIT = 20;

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

    const body = await req.json();
    const subjectId = String(body.subject_id ?? "").trim();
    const prompt = String(body.prompt ?? "").trim();
    const mode = String(body.mode ?? "explain").trim();

    if (!subjectId || !prompt) {
      return errorResponse("subject_id and prompt are required", 400, "INVALID_INPUT");
    }

    const { data: student } = await adminClient
      .from("students")
      .select("id, school_id")
      .eq("profile_id", caller.id)
      .maybeSingle();

    const homeSchoolId = student?.school_id ?? caller.school_id;
    if (!homeSchoolId && caller.role !== "super_admin") {
      return errorResponse("No school context found", 403, "FORBIDDEN");
    }

    const [{ data: instSettings }, { data: school }] = await Promise.all([
      adminClient.from("institution_settings").select("maintenance_enabled").eq("id", 1).maybeSingle(),
      homeSchoolId
        ? adminClient.from("schools").select("ai_enabled, maintenance_enabled, status, deleted_at").eq("id", homeSchoolId).single()
        : Promise.resolve({ data: { ai_enabled: true, maintenance_enabled: false, status: "active", deleted_at: null } }),
    ]);

    if (!school?.ai_enabled) {
      return errorResponse("AI Exam Prep is disabled for your school.", 403, "AI_DISABLED");
    }
    if (caller.role !== "super_admin" && (instSettings?.maintenance_enabled || school.maintenance_enabled || school.status !== "active" || school.deleted_at !== null)) {
      return errorResponse("Institution or school is suspended or in maintenance mode", 403, "MAINTENANCE_BLOCKED");
    }

    let usedToday = 0;
    if (student) {
      const startOfDay = new Date();
      startOfDay.setUTCHours(0, 0, 0, 0);
      const { count } = await adminClient
        .from("ai_study_sessions")
        .select("*", { count: "exact", head: true })
        .eq("student_id", student.id)
        .gte("created_at", startOfDay.toISOString());
      usedToday = count ?? 0;

      if (usedToday >= DAILY_LIMIT) {
        return errorResponse(`Daily AI study limit (${DAILY_LIMIT}) reached.`, 429, "QUOTA_EXCEEDED");
      }
    }

    const { data: subject } = await adminClient
      .from("subjects")
      .select("id, school_id, name, code, syllabus_summary")
      .eq("id", subjectId)
      .maybeSingle();

    if (!subject) {
      return errorResponse("Subject not found", 404, "NOT_FOUND");
    }

    // Authorize either home school subject or approved open elective
    if (caller.role !== "super_admin" && subject.school_id !== homeSchoolId) {
      let openElectiveOk = false;
      if (student) {
        const { data: cr } = await adminClient
          .from("course_registrations")
          .select("id")
          .eq("student_id", student.id)
          .eq("subject_id", subjectId)
          .in("status", ["approved", "registered"])
          .limit(1)
          .maybeSingle();
        openElectiveOk = Boolean(cr);
      }
      if (!openElectiveOk) {
        return errorResponse("Subject does not belong to your school or registered open electives", 403, "FORBIDDEN");
      }
    }

    const { data: units } = await adminClient
      .from("syllabus_units")
      .select("unit_number, title, topics_json, learning_outcomes")
      .eq("subject_id", subjectId)
      .order("unit_number");

    const syllabusContext = units && units.length > 0
      ? units.map((u: any) => `Unit ${u.unit_number}: ${u.title} (${JSON.stringify(u.topics_json)})`).join("\n")
      : subject.syllabus_summary || "Standard undergraduate syllabus.";

    const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!anthropicKey) {
      return errorResponse("AI service not configured (missing ANTHROPIC_API_KEY secret).", 503, "AI_UNCONFIGURED");
    }

    const modeDirective = switchMode(mode);
    const systemPrompt = `You are Catalyst AI Academic Tutor for subject ${subject.code} - ${subject.name}.
Mode: ${modeDirective}
Grounded Syllabus Context:
${syllabusContext}

Rules:
- Stay strictly academic and grounded in the syllabus context above when applicable; state clearly when providing general academic background.
- Never request or output personal student information.
- Conclude concisely with a reminder: "Note: AI-generated study help can contain mistakes; verify against your official syllabus."`;

    const claudeRes = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": anthropicKey,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: "claude-3-5-sonnet-latest",
        max_tokens: 1200,
        system: systemPrompt,
        messages: [{ role: "user", content: prompt }],
      }),
    });

    if (!claudeRes.ok) {
      const errTxt = await claudeRes.text();
      return errorResponse(`AI provider error: ${errTxt}`, 502, "AI_PROVIDER_ERROR");
    }

    const claudeData = await claudeRes.json();
    const replyText = claudeData.content?.[0]?.text ?? "No response generated.";
    const tokensUsed = (claudeData.usage?.input_tokens ?? 0) + (claudeData.usage?.output_tokens ?? 0);

    let savedSession: unknown = {
      prompt,
      response_markdown: replyText,
      created_at: new Date().toISOString(),
    };

    if (student) {
      const { data: ins } = await adminClient
        .from("ai_study_sessions")
        .insert({
          school_id: homeSchoolId ?? subject.school_id,
          student_id: student.id,
          subject_id: subjectId,
          prompt: `[${mode.toUpperCase()}] ${prompt}`,
          response_markdown: replyText,
          tokens_used: tokensUsed,
        })
        .select()
        .single();
      if (ins) savedSession = ins;
    }

    return jsonResponse({
      session: savedSession,
      remaining_today: student ? Math.max(0, DAILY_LIMIT - (usedToday + 1)) : DAILY_LIMIT,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});

function switchMode(mode: string): string {
  switch (mode) {
    case "practice":
      return "Generate targeted practice questions with worked solutions and common pitfalls.";
    case "mock_test":
      return "Create a structured mini mock test (MCQs + short answer) with an answer key at the bottom.";
    case "study_plan":
      return "Build a realistic day-by-day revision schedule prioritizing high-weightage units.";
    case "summarize":
      return "Produce crisp exam-ready revision notes and key formulas.";
    default:
      return "Explain the topic clearly with examples and exam pointers.";
  }
}
