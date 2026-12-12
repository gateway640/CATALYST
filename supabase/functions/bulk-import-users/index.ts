import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

interface ImportUserPayload {
  college_id: string;
  target_type: "students" | "faculty";
  rows: Array<{
    full_name: string;
    email?: string;
    pin_number?: string;
    employee_id?: string;
    department_code?: string;
    designation?: string;
    phone?: string;
    parent_name?: string;
    parent_phone?: string;
  }>;
}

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

    // Verify caller role (Must be Super Admin or College Admin)
    const { data: callerProfile } = await supabaseAdmin
      .from("profiles")
      .select("role, college_id")
      .eq("id", user.id)
      .single();

    if (!callerProfile || (callerProfile.role !== "super_admin" && callerProfile.role !== "college_admin")) {
      return new Response(JSON.stringify({ error: "Unauthorized: Admin privileges required" }), {
        status: 403,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body: ImportUserPayload = await req.json();
    const collegeId = body.college_id || callerProfile.college_id;

    if (!collegeId) {
      return new Response(JSON.stringify({ error: "Target college_id required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Verify college admin matches target college
    if (callerProfile.role === "college_admin" && callerProfile.college_id !== collegeId) {
      return new Response(JSON.stringify({ error: "Cannot import into another college" }), {
        status: 403,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Get College Code for student synthetic email generation
    const { data: college } = await supabaseAdmin
      .from("colleges")
      .select("code")
      .eq("id", collegeId)
      .single();

    if (!college) {
      return new Response(JSON.stringify({ error: "College not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Fetch department mapping
    const { data: depts } = await supabaseAdmin
      .from("departments")
      .select("id, code")
      .eq("college_id", collegeId);

    const deptMap = new Map<string, string>();
    depts?.forEach((d) => deptMap.set(d.code.toUpperCase(), d.id));

    // Audit job creation
    const { data: importJob, error: jobErr } = await supabaseAdmin
      .from("import_jobs")
      .insert({
        college_id: collegeId,
        created_by: user.id,
        target_type: body.target_type,
        status: "processing",
        total_rows: body.rows.length,
      })
      .select()
      .single();

    if (jobErr) {
      return new Response(JSON.stringify({ error: "Failed to create import job audit" }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    let successCount = 0;
    let errorCount = 0;
    const errors: Array<{ row: number; identifier?: string; reason: string }> = [];

    for (let i = 0; i < body.rows.length; i++) {
      const row = body.rows[i];
      try {
        if (body.target_type === "faculty") {
          if (!row.full_name || !row.email || !row.employee_id) {
            throw new Error("Missing required fields: full_name, email, or employee_id");
          }

          let deptId = row.department_code ? deptMap.get(row.department_code.toUpperCase()) : null;
          if (!deptId && depts && depts.length > 0) {
            deptId = depts[0].id; // Fallback to first department
          }

          if (!deptId) {
            throw new Error("No valid department found. Please create departments first.");
          }

          // Create Auth User
          const tempPassword = "TempFaculty123!";
          const { data: authData, error: createAuthErr } = await supabaseAdmin.auth.admin.createUser({
            email: row.email.trim().toLowerCase(),
            password: tempPassword,
            email_confirm: true,
            user_metadata: { full_name: row.full_name, role: "faculty", college_id: collegeId },
          });

          if (createAuthErr || !authData.user) {
            throw new Error(createAuthErr?.message || "Auth user creation failed");
          }

          // Upsert Profile
          await supabaseAdmin.from("profiles").upsert({
            id: authData.user.id,
            college_id: collegeId,
            role: "faculty",
            full_name: row.full_name.trim(),
            email: row.email.trim().toLowerCase(),
            phone: row.phone || null,
            must_change_password: true,
          });

          // Insert Faculty Record
          const { error: facErr } = await supabaseAdmin.from("faculty").insert({
            profile_id: authData.user.id,
            college_id: collegeId,
            department_id: deptId,
            employee_id: row.employee_id.trim().toUpperCase(),
            designation: row.designation || "Assistant Professor",
          });

          if (facErr) throw new Error(facErr.message);

          // Create default faculty permissions
          await supabaseAdmin.from("faculty_permissions").insert({
            faculty_id: (await supabaseAdmin.from("faculty").select("id").eq("profile_id", authData.user.id).single()).data?.id,
            college_id: collegeId,
          });

          successCount++;
        } else if (body.target_type === "students") {
          if (!row.full_name || !row.pin_number) {
            throw new Error("Missing required fields: full_name or pin_number");
          }

          const cleanPin = row.pin_number.trim().toUpperCase();
          const syntheticEmail = `${cleanPin.toLowerCase()}@${college.code.toLowerCase()}.catalyst.app`;
          const tempPassword = `Pin${cleanPin}!`;

          // Create Auth User
          const { data: authData, error: createAuthErr } = await supabaseAdmin.auth.admin.createUser({
            email: syntheticEmail,
            password: tempPassword,
            email_confirm: true,
            user_metadata: { full_name: row.full_name, role: "student", college_id: collegeId, pin_number: cleanPin },
          });

          if (createAuthErr || !authData.user) {
            throw new Error(createAuthErr?.message || "Auth user creation failed");
          }

          // Upsert Profile
          await supabaseAdmin.from("profiles").upsert({
            id: authData.user.id,
            college_id: collegeId,
            role: "student",
            full_name: row.full_name.trim(),
            email: syntheticEmail,
            phone: row.phone || null,
            must_change_password: true,
          });

          // Insert Student Record
          const { error: stuErr } = await supabaseAdmin.from("students").insert({
            profile_id: authData.user.id,
            college_id: collegeId,
            pin_number: cleanPin,
            parent_name: row.parent_name || null,
            parent_phone: row.parent_phone || null,
          });

          if (stuErr) throw new Error(stuErr.message);

          successCount++;
        }
      } catch (err: any) {
        errorCount++;
        errors.push({
          row: i + 1,
          identifier: row.email || row.pin_number || row.full_name,
          reason: err.message || "Unknown error",
        });
      }
    }

    // Update Import Job Audit Status
    const finalStatus = errorCount === 0 ? "completed" : successCount > 0 ? "partial" : "failed";
    await supabaseAdmin.from("import_jobs").update({
      status: finalStatus,
      success_rows: successCount,
      error_rows: errorCount,
      errors_json: errors,
      updated_at: new Date().toISOString(),
    }).eq("id", importJob.id);

    return new Response(
      JSON.stringify({
        job_id: importJob.id,
        status: finalStatus,
        total: body.rows.length,
        success: successCount,
        errors: errorCount,
        error_details: errors,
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
