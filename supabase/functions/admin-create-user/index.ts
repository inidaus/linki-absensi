import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type Payload = {
  email: string;
  password: string;
  fullName: string;
  phone?: string;
  role: "admin" | "operator" | "employee";
  employeeNumber?: string;
  divisionId?: string;
  positionId?: string;
  officeId?: string;
  shiftId?: string;
};

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers });
  if (req.method !== "POST") return Response.json({ error: "Method not allowed" }, { status: 405, headers });

  const authHeader = req.headers.get("Authorization") ?? "";
  const userClient = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_ANON_KEY")!, {
    global: { headers: { Authorization: authHeader } },
  });
  const adminClient = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

  const { data: caller } = await userClient.from("users").select("role").single();
  if (!caller || !["super_admin", "admin"].includes(caller.role)) {
    return Response.json({ error: "Forbidden" }, { status: 403, headers });
  }

  const payload = (await req.json()) as Payload;
  const { data: created, error: createError } = await adminClient.auth.admin.createUser({
    email: payload.email,
    password: payload.password,
    email_confirm: true,
    app_metadata: { role: payload.role },
  });
  if (createError || !created.user) {
    return Response.json({ error: createError?.message ?? "Failed to create user" }, { status: 400, headers });
  }

  const { error: profileError } = await adminClient.from("users").insert({
    id: created.user.id,
    email: payload.email,
    full_name: payload.fullName,
    phone: payload.phone,
    role: payload.role,
  });
  if (profileError) return Response.json({ error: profileError.message }, { status: 400, headers });

  if (payload.role === "employee") {
    const { error: employeeError } = await adminClient.from("employees").insert({
      user_id: created.user.id,
      employee_number: payload.employeeNumber,
      division_id: payload.divisionId,
      position_id: payload.positionId,
      office_id: payload.officeId,
      shift_id: payload.shiftId,
    });
    if (employeeError) return Response.json({ error: employeeError.message }, { status: 400, headers });
  }

  return Response.json({ userId: created.user.id }, { status: 201, headers });
});
