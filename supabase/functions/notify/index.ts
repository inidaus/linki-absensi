import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

type Payload = {
  token: string;
  title: string;
  body: string;
  data?: Record<string, string>;
};

serve(async (req) => {
  if (req.method !== "POST") return new Response("Method not allowed", { status: 405 });
  const payload = (await req.json()) as Payload;
  const serverKey = Deno.env.get("FCM_SERVER_KEY");
  if (!serverKey) return Response.json({ error: "FCM_SERVER_KEY is not configured" }, { status: 500 });

  const res = await fetch("https://fcm.googleapis.com/fcm/send", {
    method: "POST",
    headers: {
      "Authorization": `key=${serverKey}`,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      to: payload.token,
      notification: { title: payload.title, body: payload.body },
      data: payload.data ?? {},
      priority: "high",
    }),
  });

  return new Response(await res.text(), {
    status: res.status,
    headers: { "Content-Type": "application/json" },
  });
});
