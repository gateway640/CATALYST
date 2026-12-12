import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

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

    const { payment_id } = await req.json();
    if (!payment_id) {
      return new Response(JSON.stringify({ error: "payment_id is required" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Fetch payment, allocation, student, and college details
    const { data: payment, error: payErr } = await supabaseAdmin
      .from("fee_payments")
      .select(`
        id,
        receipt_number,
        amount_paid,
        payment_mode,
        transaction_ref,
        payment_date,
        fee_allocations (
          assigned_amount,
          paid_amount,
          fee_structures (
            name,
            total_amount
          ),
          students (
            pin_number,
            profiles (
              full_name,
              email
            )
          )
        ),
        colleges (
          name,
          code
        )
      `)
      .eq("id", payment_id)
      .single();

    if (payErr || !payment) {
      return new Response(JSON.stringify({ error: "Payment record not found" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const allocation = (payment as any).fee_allocations;
    const student = allocation?.students;
    const profile = student?.profiles;
    const structure = allocation?.fee_structures;
    const college = (payment as any).colleges;

    // Render HTML Receipt
    const receiptHtml = `
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <title>Receipt ${payment.receipt_number}</title>
  <style>
    body { font-family: monospace; padding: 40px; color: #111; }
    .header { border-bottom: 2px solid #111; padding-bottom: 20px; margin-bottom: 20px; }
    .title { font-size: 24px; font-weight: bold; }
    .sub { font-size: 14px; color: #555; }
    .meta { margin: 20px 0; line-height: 1.6; }
    .table { width: 100%; border-collapse: collapse; margin-top: 20px; }
    .table th, .table td { border: 1px solid #ddd; padding: 10px; text-align: left; }
    .table th { background: #f5f5f5; }
    .footer { margin-top: 40px; border-top: 1px solid #eee; padding-top: 15px; font-size: 12px; color: #777; }
  </style>
</head>
<body>
  <div class="header">
    <div class="title">${college?.name || "CATALYST COLLEGE"}</div>
    <div class="sub">Official Fee Payment Receipt</div>
  </div>
  <div class="meta">
    <strong>Receipt No:</strong> ${payment.receipt_number}<br>
    <strong>Date:</strong> ${payment.payment_date}<br>
    <strong>Student Name:</strong> ${profile?.full_name || "N/A"}<br>
    <strong>PIN:</strong> ${student?.pin_number || "N/A"}<br>
    <strong>Payment Mode:</strong> ${payment.payment_mode.toUpperCase()}<br>
    ${payment.transaction_ref ? `<strong>Transaction Ref:</strong> ${payment.transaction_ref}<br>` : ""}
  </div>
  <table class="table">
    <thead>
      <tr>
        <th>Fee Description</th>
        <th>Total Amount</th>
        <th>Amount Paid This Receipt</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>${structure?.name || "Tuition / Academic Dues"}</td>
        <td>₹${structure?.total_amount || allocation?.assigned_amount || "0.00"}</td>
        <td><strong>₹${payment.amount_paid}</strong></td>
      </tr>
    </tbody>
  </table>
  <div class="footer">
    This is a computer-generated receipt issued through Catalyst Education Platform.
  </div>
</body>
</html>
    `.trim();

    return new Response(
      JSON.stringify({
        receipt_number: payment.receipt_number,
        html: receiptHtml,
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
