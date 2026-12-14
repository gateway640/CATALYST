import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import {
  authenticateCaller,
  corsHeaders,
  createAdminClient,
  errorResponse,
  jsonResponse,
} from "../_shared/edge_utils.ts";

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

    const { payment_id } = await req.json();
    if (!payment_id) {
      return errorResponse("payment_id is required", 400, "INVALID_INPUT");
    }

    const [{ data: inst }, { data: payment, error: payErr }] = await Promise.all([
      adminClient.from("institution").select("name, short_code, address").eq("id", 1).maybeSingle(),
      adminClient
        .from("fee_payments")
        .select(`
          id, school_id, receipt_number, amount_paid, payment_mode, transaction_ref, payment_date,
          fee_allocations (
            assigned_amount, discount_amount, paid_amount, student_id,
            fee_structures ( name, total_amount ),
            students ( profile_id, pin_number, profiles ( full_name, email ) )
          ),
          schools ( name, code )
        `)
        .eq("id", payment_id)
        .maybeSingle(),
    ]);

    if (payErr || !payment) {
      return errorResponse("Payment record not found", 404, "NOT_FOUND");
    }

    const allocation = (payment as any).fee_allocations;
    const student = allocation?.students;

    const isAuthorized =
      caller.role === "super_admin" ||
      (caller.role === "school_admin" && caller.school_id === payment.school_id) ||
      (caller.role === "student" && student?.profile_id === caller.id);

    if (!isAuthorized) {
      return errorResponse("Not authorized to view this fee receipt", 403, "FORBIDDEN");
    }

    const profile = student?.profiles;
    const structure = allocation?.fee_structures;
    const school = (payment as any).schools;

    const receiptHtml = `<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Receipt ${payment.receipt_number}</title>
  <style>
    body { font-family: ui-monospace, monospace; padding: 36px; color: #171717; max-width: 720px; margin: auto; }
    .header { border-bottom: 2px solid #171717; padding-bottom: 16px; margin-bottom: 20px; }
    .title { font-size: 22px; font-weight: 600; }
    .sub { font-size: 13px; color: #525252; margin-top: 4px; }
    .meta { margin: 16px 0; line-height: 1.7; font-size: 14px; }
    .table { width: 100%; border-collapse: collapse; margin-top: 20px; }
    .table th, .table td { border: 1px solid #d4d4d8; padding: 10px; text-align: left; }
    .table th { background: #f4f4f5; }
    .footer { margin-top: 32px; border-top: 1px solid #e4e4e7; padding-top: 12px; font-size: 12px; color: #737373; }
  </style>
</head>
<body>
  <div class="header">
    <div class="title">${inst?.name || "CATALYST INSTITUTION"}</div>
    <div class="sub">${school?.name || "Academic School"} • Official Fee Payment Receipt${inst?.address ? ` • ${inst.address}` : ""}</div>
  </div>
  <div class="meta">
    <strong>Receipt No:</strong> ${payment.receipt_number}<br>
    <strong>Payment Date:</strong> ${payment.payment_date}<br>
    <strong>Student Name:</strong> ${profile?.full_name || "N/A"}<br>
    <strong>Student PIN:</strong> ${student?.pin_number || "N/A"}<br>
    <strong>Payment Mode:</strong> ${String(payment.payment_mode).toUpperCase()}<br>
    ${payment.transaction_ref ? `<strong>Reference No:</strong> ${payment.transaction_ref}<br>` : ""}
  </div>
  <table class="table">
    <thead>
      <tr>
        <th>Fee Description</th>
        <th>Assigned Net</th>
        <th>Paid This Receipt</th>
        <th>Total Paid</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>${structure?.name || "Academic Fee"}</td>
        <td>Rs. ${Math.max(0, Number(allocation?.assigned_amount ?? 0) - Number(allocation?.discount_amount ?? 0)).toFixed(2)}</td>
        <td><strong>Rs. ${Number(payment.amount_paid).toFixed(2)}</strong></td>
        <td>Rs. ${Number(allocation?.paid_amount ?? 0).toFixed(2)}</td>
      </tr>
    </tbody>
  </table>
  <div class="footer">
    System-generated receipt issued via Catalyst. Verify with your institution accounts office.
  </div>
</body>
</html>`;

    return jsonResponse({
      receipt_number: payment.receipt_number,
      html: receiptHtml,
    });
  } catch (err) {
    return errorResponse(err instanceof Error ? err.message : "Internal error", 500);
  }
});
