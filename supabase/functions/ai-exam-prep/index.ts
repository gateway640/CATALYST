import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const DAILY_LIMIT = 20;

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseAdmin = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "",
      { auth: { autoRefreshToken: false, persistSession: false } }
    );

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing authorization header" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const token = authHeader.replace("Bearer ", "");
    const { data: { user }, error: authErr } = await supabaseAdmin.auth.getUser(token);
    if (authErr || !user) {
      return new Response(JSON.stringify({ error: "Invalid token" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { subject_id, prompt } = await req.json();
    if (!subject_id || !prompt || typeof prompt !== "string") {
      return new Response(JSON.stringify({ error: "subject_id and prompt are required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { data: student } = await supabaseAdmin
      .from("students")
      .select("id, college_id")
      .eq("profile_id", user.id)
      .single();

    if (!student) {
      return new Response(JSON.stringify({ error: "Student profile not found" }), {
        status: 403,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Check per-college AI feature flag
    const { data: settings } = await supabaseAdmin
      .from("college_settings")
      .select("ai_enabled")
      .eq("college_id", student.college_id)
      .single();

    if (settings && settings.ai_enabled === false) {
      return new Response(JSON.stringify({ error: "AI Exam Prep is disabled for your college." }), {
        status: 403,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Check daily rate limit
    const startOfDay = new Date();
    startOfDay.setUTCHours(0, 0, 0, 0);
    const { count } = await supabaseAdmin
      .from("ai_study_sessions")
      .select("*", { count: "exact", head: true })
      .eq("student_id", student.id)
      .gte("created_at", startOfDay.toISOString());

    if ((count ?? 0) >= DAILY_LIMIT) {
      return new Response(JSON.stringify({ error: `Daily AI study limit (${DAILY_LIMIT}) reached.` }), {
        status: 429,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Fetch subject syllabus context
    const { data: subject } = await supabaseAdmin
      .from("subjects")
      .select("name, code, syllabus_summary")
      .eq("id", subject_id)
      .eq("college_id", student.college_id)
      .single();

    if (!subject) {
      return new Response(JSON.stringify({ error: "Subject not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
    if (!anthropicKey) {
      return new Response(
        JSON.stringify({ error: "AI service not configured (missing ANTHROPIC_API_KEY secret)." }),
        { status: 503, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const systemPrompt = `You are Catalyst AI Tutor helping a college student prepare for ${subject.code} - ${subject.name}.
Syllabus context: ${subject.syllabus_summary || "Standard undergraduate curriculum."}
Provide clear, structured, exam-focused explanations, practice questions, or summaries in Markdown.`;

    const claudeRes = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": anthropicKey,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: "claude-3-5-sonnet-latest",
        max_tokens: 1024,
        system: systemPrompt,
        messages: [{ role: "user", content: prompt }],
      }),
    });

    if (!claudeRes.ok) {
      const errText = await claudeRes.text();
      return new Response(JSON.stringify({ error: `AI provider error: ${errText}` }), {
        status: 502,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const claudeData = await claudeRes.json();
    const replyText = claudeData.content?.[0]?.text ?? "No response generated.";
    const tokensUsed = (claudeData.usage?.input_tokens ?? 0) + (claudeData.usage?.output_tokens ?? 0);

    const { data: savedSession } = await supabaseAdmin
      .from("ai_study_sessions")
      .insert({
        college_id: student.college_id,
        student_id: student.id,
        subject_id,
        prompt,
        response_markdown: replyText,
        tokens_used: tokensUsed,
      })
      .select()
      .single();

    return new Response(
      JSON.stringify({
        session: savedSession,
        remaining_today: DAILY_LIMIT - ((count ?? 0) + 1),
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    return new Response(JSON.stringify({ error: err.message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
