import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";
import {
  corsHeaders,
  createAdminClient,
  errorResponse,
  getClientIp,
  jsonResponse,
} from "../_shared/edge_utils.ts";

interface LoginPayload {
  login_type: "pin" | "email";
  pin?: string;
  email?: string;
  password: string;
}

const MAX_ATTEMPTS = 5;
const LOCK_MINUTES = 15;

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (req.method !== "POST") {
    return errorResponse("Method not allowed", 405);
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const adminClient = createAdminClient();
    const authClient = createClient(supabaseUrl, anonKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });

    const body = (await req.json()) as LoginPayload;
    const password = body.password ?? "";
    const loginType = body.login_type === "pin" ? "pin" : "email";

    let identifierKey = "";
    let resolvedEmail = "";

    if (loginType === "pin") {
      const cleanPin = (body.pin ?? "").trim().toUpperCase();
      if (!cleanPin || !password) {
        return errorResponse("PIN number and password are required", 400, "INVALID_INPUT");
      }
      identifierKey = `pin:${cleanPin}`;

      // Look up globally unique student PIN -> resolved auth email (supports legacy + single-college emails)
      const { data: student } = await adminClient
        .from("students")
        .select("id, pin_number, profiles!inner(id, email, role, school_id, status, deleted_at)")
        .ilike("pin_number", cleanPin)
        .maybeSingle();

      const linkedProfile = (student as any)?.profiles;
      if (linkedProfile?.email && linkedProfile.deleted_at === null) {
        resolvedEmail = String(linkedProfile.email).trim().toLowerCase();
      }
    } else {
      const cleanEmail = (body.email ?? "").trim().toLowerCase();
      if (!cleanEmail || !password) {
        return errorResponse("Email and password are required", 400, "INVALID_INPUT");
      }
      identifierKey = `email:${cleanEmail}`;
      resolvedEmail = cleanEmail;
    }

    const clientIp = getClientIp(req) ?? "unknown";

    // Rate-limit / brute-force protection
    const { data: attempt } = await adminClient
      .from("auth_attempts")
      .select("id, failed_count, locked_until")
      .eq("identifier_key", identifierKey)
      .maybeSingle();

    if (attempt?.locked_until && new Date(attempt.locked_until) > new Date()) {
      return errorResponse(
        `Too many failed attempts. Try again after ${LOCK_MINUTES} minutes.`,
        429,
        "ACCOUNT_LOCKED",
      );
    }

    if (!resolvedEmail) {
      await recordFailure(adminClient, identifierKey, clientIp, attempt);
      return errorResponse("Invalid PIN or password", 401, "INVALID_CREDENTIALS");
    }

    const { data: signInData, error: signInErr } = await authClient.auth.signInWithPassword({
      email: resolvedEmail,
      password,
    });

    if (signInErr || !signInData.session || !signInData.user) {
      await recordFailure(adminClient, identifierKey, clientIp, attempt);
      return errorResponse("Invalid credentials", 401, "INVALID_CREDENTIALS");
    }

    const { data: profile } = await adminClient
      .from("profiles")
      .select("id, role, school_id, status, deleted_at, must_change_password, consent_accepted_at")
      .eq("id", signInData.user.id)
      .maybeSingle();

    if (!profile || profile.deleted_at !== null || profile.status === "suspended") {
      return errorResponse("Your account is suspended or inactive", 403, "ACCOUNT_INACTIVE");
    }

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
      school_id: profile.school_id,
      must_change_password: profile.must_change_password,
      consent_accepted: profile.consent_accepted_at !== null,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});

async function recordFailure(
  adminClient: ReturnType<typeof createAdminClient>,
  identifierKey: string,
  clientIp: string,
  attempt: { id: string; failed_count: number; locked_until: string | null } | null,
) {
  const nextCount = (attempt?.failed_count ?? 0) + 1;
  const lockedUntil = nextCount >= MAX_ATTEMPTS
    ? new Date(Date.now() + LOCK_MINUTES * 60 * 1000).toISOString()
    : null;

  if (attempt) {
    await adminClient
      .from("auth_attempts")
      .update({
        failed_count: nextCount,
        locked_until: lockedUntil,
        ip_address: clientIp,
        last_attempt_at: new Date().toISOString(),
      })
      .eq("id", attempt.id);
  } else {
    await adminClient.from("auth_attempts").insert({
      identifier_key: identifierKey,
      ip_address: clientIp,
      failed_count: 1,
      locked_until: lockedUntil,
    });
  }
}
