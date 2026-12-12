import { createClient, SupabaseClient } from "npm:@supabase/supabase-js@2";

export const corsHeaders: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-app-version",
  "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
};

export function jsonResponse(
  data: unknown,
  status = 200,
): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

export function errorResponse(
  message: string,
  status = 400,
  code?: string,
): Response {
  return jsonResponse({ error: message, code: code ?? null }, status);
}

export function createAdminClient(): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  if (!url || !serviceRoleKey) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY");
  }
  return createClient(url, serviceRoleKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
    },
  });
}

export function createAnonClient(): SupabaseClient {
  const url = Deno.env.get("SUPABASE_URL") ?? "";
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
  if (!url || !anonKey) {
    throw new Error("Missing SUPABASE_URL or SUPABASE_ANON_KEY");
  }
  return createClient(url, anonKey, {
    auth: {
      persistSession: false,
      autoRefreshToken: false,
    },
  });
}

export function getClientIp(req: Request): string {
  const forwarded = req.headers.get("x-forwarded-for");
  if (forwarded) {
    return forwarded.split(",")[0].trim();
  }
  return req.headers.get("cf-connecting-ip") ?? "unknown";
}

export interface CallerProfile {
  id: string;
  role: "super_admin" | "college_admin" | "faculty" | "student";
  college_id: string | null;
  status: string;
  deleted_at: string | null;
}

export async function authenticateCaller(
  req: Request,
  adminClient: SupabaseClient,
): Promise<{ caller: CallerProfile | null; error: Response | null }> {
  const authHeader = req.headers.get("Authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return { caller: null, error: errorResponse("Missing bearer token", 401, "UNAUTHORIZED") };
  }
  const token = authHeader.replace("Bearer ", "").trim();
  const { data: userData, error: userErr } = await adminClient.auth.getUser(token);
  if (userErr || !userData.user) {
    return { caller: null, error: errorResponse("Invalid or expired token", 401, "UNAUTHORIZED") };
  }

  const { data: profile, error: profErr } = await adminClient
    .from("profiles")
    .select("id, role, college_id, status, deleted_at")
    .eq("id", userData.user.id)
    .maybeSingle();

  if (profErr || !profile || profile.deleted_at !== null || profile.status !== "active") {
    return { caller: null, error: errorResponse("Account is inactive or not found", 403, "FORBIDDEN") };
  }

  return { caller: profile as CallerProfile, error: null };
}
