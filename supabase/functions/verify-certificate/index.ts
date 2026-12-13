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
    let tokenOrSerial = "";
    if (req.method === "GET") {
      const url = new URL(req.url);
      tokenOrSerial = url.searchParams.get("token") ?? url.searchParams.get("serial") ?? "";
    } else if (req.method === "POST") {
      const body = await req.json();
      tokenOrSerial = String(body.token ?? body.serial ?? body.token_or_serial ?? "");
    } else {
      return errorResponse("Method not allowed", 405);
    }

    tokenOrSerial = tokenOrSerial.trim();
    if (!tokenOrSerial) {
      return errorResponse("Certificate token or serial number is required", 400, "INVALID_INPUT");
    }

    const adminClient = createAdminClient();
    const { data, error } = await adminClient.rpc("verify_certificate_public", {
      p_token_or_serial: tokenOrSerial,
    });

    if (error) {
      return errorResponse(error.message, 500, "VERIFY_FAILED");
    }

    return jsonResponse(data ?? { found: false });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
