import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2";

export const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

export function jsonResponse(data: unknown, status = 200): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

export function errorResponse(
  message: string,
  status = 400,
  code = "ERROR",
): Response {
  return jsonResponse({ error: message, code }, status);
}

export function createAdminClient(): SupabaseClient {
  const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
  return createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export function getClientIp(req: Request): string | null {
  const forwarded = req.headers.get("x-forwarded-for");
  if (!forwarded) return req.headers.get("x-real-ip");
  return forwarded.split(",")[0]?.trim() ?? null;
}

export interface CallerProfile {
  id: string;
  role: "super_admin" | "school_admin" | "faculty" | "student";
  school_id: string | null;
  status: string;
  deleted_at: string | null;
  full_name: string;
  email: string | null;
}

export async function authenticateCaller(
  req: Request,
  adminClient: SupabaseClient,
): Promise<{ caller: CallerProfile | null; error: Response | null }> {
  const authHeader = req.headers.get("Authorization") ?? "";
  const token = authHeader.replace(/^Bearer\s+/i, "").trim();
  if (!token) {
    return {
      caller: null,
      error: errorResponse("Missing authorization header", 401, "UNAUTHORIZED"),
    };
  }

  const { data: userData, error: userErr } = await adminClient.auth.getUser(token);
  if (userErr || !userData.user) {
    return {
      caller: null,
      error: errorResponse("Invalid or expired session token", 401, "UNAUTHORIZED"),
    };
  }

  const { data: profile, error: profErr } = await adminClient
    .from("profiles")
    .select("id, role, school_id, status, deleted_at, full_name, email")
    .eq("id", userData.user.id)
    .maybeSingle();

  if (profErr || !profile || profile.deleted_at !== null || profile.status === "suspended") {
    return {
      caller: null,
      error: errorResponse("Account inactive or suspended", 403, "ACCOUNT_INACTIVE"),
    };
  }

  return { caller: profile as CallerProfile, error: null };
}
