import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function jsonResponse(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function errorResponse(message: string, status = 400, code = "ERROR") {
  return jsonResponse({ error: message, code }, status);
}

interface OmrProcessPayload {
  omr_exam_id: string;
  batch_id?: string;
  storage_path: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const adminClient = createClient(supabaseUrl, serviceRoleKey);

    const authHeader = req.headers.get("Authorization") ?? "";
    const token = authHeader.replace("Bearer ", "").trim();
    if (!token) {
      return errorResponse("Missing authorization header", 401, "UNAUTHORIZED");
    }

    const { data: userData } = await adminClient.auth.getUser(token);
    if (!userData.user) {
      return errorResponse("Invalid session token", 401, "UNAUTHORIZED");
    }

    const { data: caller } = await adminClient
      .from("profiles")
      .select("id, role, college_id, status, deleted_at")
      .eq("id", userData.user.id)
      .maybeSingle();

    if (!caller || caller.deleted_at || caller.status === "suspended") {
      return errorResponse("Account inactive or suspended", 403, "ACCOUNT_INACTIVE");
    }

    if (caller.role !== "faculty" && caller.role !== "college_admin" && caller.role !== "super_admin") {
      return errorResponse("Only faculty or college admin can run OMR processing", 403, "FORBIDDEN");
    }

    const body = (await req.json()) as OmrProcessPayload;
    if (!body.omr_exam_id || !body.storage_path) {
      return errorResponse("omr_exam_id and storage_path are required", 400, "INVALID_INPUT");
    }

    const { data: omrExam, error: examErr } = await adminClient
      .from("omr_exams")
      .select(`
        id, college_id, exam_subject_id, template_id, answer_keys_json, marking_scheme_json,
        omr_templates(question_count, option_count, pin_digits),
        exam_subjects(section_id)
      `)
      .eq("id", body.omr_exam_id)
      .maybeSingle();

    if (examErr || !omrExam) {
      return errorResponse("OMR exam configuration not found", 404, "OMR_EXAM_NOT_FOUND");
    }

    if (caller.role !== "super_admin" && caller.college_id !== omrExam.college_id) {
      return errorResponse("Tenant isolation violation", 403, "FORBIDDEN");
    }

    const { data: settings } = await adminClient
      .from("college_settings")
      .select("omr_enabled, maintenance_enabled, status")
      .eq("college_id", omrExam.college_id)
      .single();

    if (!settings?.omr_enabled) {
      return errorResponse("OMR module is disabled for this college", 403, "OMR_DISABLED");
    }
    if (settings.maintenance_enabled || settings.status !== "active") {
      return errorResponse("College is suspended or in maintenance mode", 403, "MAINTENANCE_BLOCKED");
    }

    const omrServiceUrl = Deno.env.get("OMR_SERVICE_URL");
    if (!omrServiceUrl) {
      return errorResponse(
        "OMR_SERVICE_URL is not configured in Supabase secrets. Deploy services/omr_service and set OMR_SERVICE_URL.",
        503,
        "OMR_SERVICE_UNCONFIGURED",
      );
    }

    if (!body.storage_path.startsWith(`${omrExam.college_id}/`)) {
      return errorResponse("Invalid storage path prefix for college", 403, "INVALID_PATH");
    }

    const { data: signed, error: signErr } = await adminClient.storage
      .from("omr-scans")
      .createSignedUrl(body.storage_path, 120);

    if (signErr || !signed?.signedUrl) {
      return errorResponse("Could not generate signed URL for scan image", 400, "SIGNED_URL_FAILED");
    }

    const tpl = (omrExam as any).omr_templates ?? {};
    const expectedSectionId: string | null = (omrExam as any).exam_subjects?.section_id ?? null;
    const omrSecret = Deno.env.get("OMR_SERVICE_SECRET") ?? "";

    const cvResp = await fetch(`${omrServiceUrl.replace(/\/$/, "")}/api/v1/process-omr`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        ...(omrSecret ? { "x-omr-secret": omrSecret } : {}),
      },
      body: JSON.stringify({
        image_url: signed.signedUrl,
        question_count: tpl.question_count ?? 50,
        option_count: tpl.option_count ?? 4,
        pin_digits: tpl.pin_digits ?? 10,
        answer_keys: omrExam.answer_keys_json ?? {},
        marking_scheme: omrExam.marking_scheme_json ?? {},
      }),
    });

    if (!cvResp.ok) {
      const errTxt = await cvResp.text();
      return errorResponse(`OMR vision service error: ${errTxt}`, 502, "OMR_CV_ERROR");
    }

    const cv = await cvResp.json();
    const detectedPin: string | null = cv.detected_pin ?? null;
    const flags: string[] = Array.isArray(cv.flags) ? [...cv.flags] : [];

    let matchedStudentId: string | null = null;
    let matchedStudentInfo: Record<string, unknown> | null = null;
    let scanStatus = "not_found";

    if (cv.status === "unreadable") {
      scanStatus = "error";
    } else if (detectedPin && !detectedPin.includes("?")) {
      const { data: student } = await adminClient
        .from("students")
        .select("id, pin_number, profiles(full_name)")
        .eq("college_id", omrExam.college_id)
        .ilike("pin_number", detectedPin)
        .maybeSingle();

      if (student) {
        matchedStudentId = student.id;
        matchedStudentInfo = {
          id: student.id,
          pin_number: student.pin_number,
          full_name: (student as any).profiles?.full_name ?? "Student",
        };

        if (expectedSectionId) {
          const { data: inSection } = await adminClient
            .from("class_enrollments")
            .select("id")
            .eq("student_id", student.id)
            .eq("section_id", expectedSectionId)
            .eq("status", "active")
            .maybeSingle();
          if (!inSection) {
            flags.push("WRONG_SECTION");
          }
        }

        const { data: existingResult } = await adminClient
          .from("omr_results")
          .select("id, scan_id")
          .eq("omr_exam_id", omrExam.id)
          .eq("student_id", student.id)
          .maybeSingle();

        if (existingResult) {
          flags.push("DUPLICATE_PIN");
          scanStatus = "duplicate";
        } else if (flags.length > 0) {
          scanStatus = "flagged";
        } else {
          scanStatus = "matched";
        }
      } else {
        flags.push("STUDENT_NOT_FOUND");
        scanStatus = "not_found";
      }
    } else {
      flags.push("PIN_INCOMPLETE");
      scanStatus = "not_found";
    }

    const { data: scanRow, error: scanInsErr } = await adminClient
      .from("omr_scans")
      .insert({
        college_id: omrExam.college_id,
        omr_exam_id: omrExam.id,
        exam_subject_id: omrExam.exam_subject_id,
        template_id: omrExam.template_id,
        batch_id: body.batch_id ?? null,
        student_id: matchedStudentId,
        detected_pin: detectedPin,
        detected_set: cv.detected_set ?? null,
        storage_path: body.storage_path,
        score: cv.score ?? 0,
        responses_json: cv.responses ?? {},
        flags_json: flags,
        confidence_score: cv.confidence_min ?? null,
        processing_ms: cv.processing_ms ?? null,
        status: scanStatus,
        scanned_by: caller.id,
      })
      .select()
      .single();

    if (scanInsErr || !scanRow) {
      return errorResponse(scanInsErr?.message ?? "Failed to persist scan", 500, "DB_ERROR");
    }

    if (matchedStudentId && scanStatus !== "duplicate") {
      await adminClient.from("omr_results").upsert(
        {
          college_id: omrExam.college_id,
          scan_id: scanRow.id,
          omr_exam_id: omrExam.id,
          student_id: matchedStudentId,
          correct_count: cv.correct_count ?? 0,
          incorrect_count: cv.incorrect_count ?? 0,
          unmarked_count: cv.unmarked_count ?? 0,
          multi_count: cv.multi_count ?? 0,
          total_score: cv.score ?? 0,
          per_question_json: cv.responses ?? {},
        },
        { onConflict: "omr_exam_id,student_id" },
      );
    }

    return jsonResponse({
      scan: scanRow,
      student: matchedStudentInfo,
      evaluation: cv,
      flags,
      status: scanStatus,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
