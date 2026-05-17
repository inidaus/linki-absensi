import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type Payload = {
  officeId: string;
  latitude: number;
  longitude: number;
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });

  const auth = req.headers.get("Authorization") ?? "";
  const supabase = createClient(
    Deno.env.get("SUPABASE_URL")!,
    Deno.env.get("SUPABASE_ANON_KEY")!,
    { global: { headers: { Authorization: auth } } },
  );

  const payload = (await req.json()) as Payload;
  const { data: office, error } = await supabase
    .from("offices")
    .select("id, latitude, longitude, radius_meters")
    .eq("id", payload.officeId)
    .single();

  if (error || !office) {
    return Response.json({ error: "Office not found" }, { status: 404, headers: corsHeaders });
  }

  const distance = haversineMeters(payload.latitude, payload.longitude, Number(office.latitude), Number(office.longitude));
  return Response.json({
    valid: distance <= office.radius_meters,
    distanceMeters: Math.round(distance * 100) / 100,
    radiusMeters: office.radius_meters,
  }, { headers: corsHeaders });
});

function haversineMeters(lat1: number, lon1: number, lat2: number, lon2: number) {
  const toRad = (value: number) => (value * Math.PI) / 180;
  const radius = 6371000;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a = Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return radius * 2 * Math.asin(Math.sqrt(a));
}
