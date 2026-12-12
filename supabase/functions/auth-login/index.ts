import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  corsHeaders,
  createAdminClient,
  createAnonClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

const MAX_FAILED_ATTEMPTS = 5;
const LOCK_MINUTES = 15;

interface LoginPayload {
  mode: "staff" | "pin";
  email?: string;
  college_code?: string;
  pin?: string;
  password?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const body = (await req.json()) as LoginPayload;
    const password = body.password ?? "";
    if (!password || password.length < 6) {
      return errorResponse("Password is required", 400, "INVALID_INPUT");
    }

    const adminClient = createAdminClient();
    const anonClient = createAnonClient();
    const ip = getClientIp(req);

    let resolvedEmail = "";
    let identifier = "";

    if (body.mode === "pin") {
      const collegeCode = (body.college_code ?? "").trim().toLowerCase();
      const pin = (body.pin ?? "").trim().toLowerCase();
      if (!collegeCode || !pin) {
        return errorResponse("College code and PIN are required", 400, "INVALID_INPUT");
      }

      const { data: college } = await adminClient
        .from("colleges")
        .select("id, code, deleted_at")
        .eq("code", collegeCode)
        .is("deleted_at", null)
        .maybeSingle();

      if (!college) {
        return errorResponse("Invalid credentials", 401, "INVALID_CREDENTIALS");
      }

      resolvedEmail = `${pin}@${collegeCode}.catalyst.app`;
      identifier = `pin:${collegeCode}:${pin}`;
    } else if (body.mode === "staff") {
      const email = (body.email ?? "").trim().toLowerCase();
      if (!email || !email.includes("@")) {
        return errorResponse("Valid email is required", 400, "INVALID_INPUT");
      }
      resolvedEmail = email;
      identifier = `staff:${email}`;
    } else {
      return errorResponse("Invalid login mode", 400, "INVALID_MODE");
    }

    // Check rate-limit / lock status
    const { data: attempt } = await adminClient
      .from("auth_attempts")
      .select("id, failed_count, locked_until")
      .eq("identifier", identifier)
      .eq("ip_address", ip)
      .maybeSingle();

    if (attempt?.locked_until && new Date(attempt.locked_until) > new Date()) {
      return errorResponse(
        `Too many failed login attempts. Try again after ${new Date(attempt.locked_until).toISOString()}`,
        429,
        "RATE_LIMITED",
      );
    }

    const { data: signInData, error: signInErr } = await anonClient.auth.signInWithPassword({
      email: resolvedEmail,
      password,
    });

    if (signInErr || !signInData.session || !signInData.user) {
      const nextCount = (attempt?.failed_count ?? 0) + 1;
      const lockedUntil =
        nextCount >= MAX_FAILED_ATTEMPTS
          ? new Date(Date.now() + LOCK_MINUTES * 60 * 1000).toISOString()
          : null;

      await adminClient.from("auth_attempts").upsert(
        {
          identifier,
          ip_address: ip,
          failed_count: nextCount,
          locked_until: lockedUntil,
          last_attempt_at: new Date().toISOString(),
        },
        { onConflict: "identifier,ip_address" },
      );

      if (lockedUntil) {
        return errorResponse(
          `Account temporarily locked for ${LOCK_MINUTES} minutes due to repeated failed attempts.`,
          429,
          "RATE_LIMITED",
        );
      }
      return errorResponse("Invalid credentials", 401, "INVALID_CREDENTIALS");
    }

    // Verify profile is active & not soft-deleted
    const { data: profile } = await adminClient
      .from("profiles")
      .select("id, role, college_id, status, deleted_at, must_change_password, consent_accepted_at")
      .eq("id", signInData.user.id)
      .maybeSingle();

    if (!profile || profile.deleted_at !== null || profile.status === "suspended") {
      return errorResponse("Your account is suspended or inactive", 403, "ACCOUNT_INACTIVE");
    }

    // Reset failed attempts and record last_login_at
    if (attempt) {
      await adminClient
        .from("auth_attempts")
        .update({ failed_count: 0, locked_until: null, last_attempt_at: new Date().toISOString() })
        .eq("id", attempt.id);
    }

    await adminClient
      .from("profiles")
      .update({ last_login_at: new Date().toISOString(), status: "active" })
      .eq("id", signInData.user.id);

    return jsonResponse({
      access_token: signInData.session.access_token,
      refresh_token: signInData.session.refresh_token,
      expires_in: signInData.session.expires_in,
      role: profile.role,
      college_id: profile.college_id,
      must_change_password: profile.must_change_password,
      consent_accepted: profile.consent_accepted_at !== null,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
