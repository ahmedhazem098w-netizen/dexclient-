/**
 * DEX Push Notification Worker
 * ─────────────────────────────
 * Cloudflare Worker يُرسل FCM Push Notifications
 * عند INSERT جديد في جدول notifications (عبر Supabase Database Webhook)
 *
 * Deploy:
 *   npm install -g wrangler
 *   wrangler login
 *   wrangler secret put WEBHOOK_SECRET
 *   wrangler secret put SUPABASE_URL
 *   wrangler secret put SUPABASE_SERVICE_ROLE_KEY
 *   wrangler secret put G_SERVICE_ACCOUNT   (JSON string كامل لـ Firebase Service Account)
 *   wrangler secret put G_PROJECT_ID        (Firebase Project ID)
 *   wrangler deploy
 *
 * Supabase Webhook Setup:
 *   Dashboard → Database → Webhooks → New Webhook
 *   - Table: notifications
 *   - Events: INSERT
 *   - URL: https://<worker>.workers.dev
 *   - Header: X-Webhook-Secret: <WEBHOOK_SECRET value>
 */

export default {
  async fetch(request, env) {
    if (request.method !== "POST") {
      return new Response("Method Not Allowed", { status: 405 });
    }

    // التحقق من Supabase Webhook Secret
    const secret = request.headers.get("X-Webhook-Secret");
    if (!secret || secret !== env.WEBHOOK_SECRET) {
      return new Response("Unauthorized", { status: 401 });
    }

    let payload;
    try {
      payload = await request.json();
    } catch {
      return new Response("Invalid JSON", { status: 400 });
    }

    const record = payload?.record;
    if (!record?.user_id) {
      return new Response("Missing user_id in record", { status: 400 });
    }

    // جلب FCM tokens النشطة للمستخدم من Supabase
    let tokens;
    try {
      const tokensRes = await fetch(
        `${env.SUPABASE_URL}/rest/v1/user_fcm_tokens?user_id=eq.${record.user_id}&is_active=eq.true&select=token`,
        {
          headers: {
            apikey: env.SUPABASE_SERVICE_ROLE_KEY,
            Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
          },
        }
      );
      tokens = await tokensRes.json();
    } catch (err) {
      return new Response(`Failed to fetch tokens: ${err.message}`, {
        status: 500,
      });
    }

    if (!Array.isArray(tokens) || tokens.length === 0) {
      return new Response(JSON.stringify({ message: "No active tokens" }), {
        status: 200,
        headers: { "Content-Type": "application/json" },
      });
    }

    // الحصول على Google OAuth2 Access Token
    let accessToken;
    try {
      accessToken = await getGoogleAccessToken(env);
    } catch (err) {
      return new Response(`Failed to get Google token: ${err.message}`, {
        status: 500,
      });
    }

    // إرسال متوازي لكل الأجهزة
    const results = await Promise.allSettled(
      tokens.map(({ token }) =>
        sendFcmMessage(token, record, accessToken, env)
      )
    );

    const succeeded = results.filter((r) => r.status === "fulfilled").length;
    const failed = results.filter((r) => r.status === "rejected").length;

    return new Response(
      JSON.stringify({ succeeded, failed, total: tokens.length }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  },
};

// ─── إرسال رسالة FCM لجهاز واحد ──────────────────────────────
async function sendFcmMessage(token, record, accessToken, env) {
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${env.G_PROJECT_ID}/messages:send`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${accessToken}`,
      },
      body: JSON.stringify({
        message: {
          token,
          // data-only message: Flutter handler يعرض الإشعار بالأيقونة الكاملة في كل الحالات
          data: {
            notification_id: String(record.id ?? ""),
            type: String(record.notification_type ?? "general"),
            link: String(record.link ?? ""),
            entity_id: String(record.entity_id ?? ""),
            title: String(record.title ?? "DEX"),
            body: String(record.message ?? ""),
          },
          android: {
            priority: "high",
          },
          apns: {
            headers: {
              // background push يوقظ التطبيق ليعرض local notification بالأيقونة الصحيحة
              "apns-push-type": "background",
            },
            payload: {
              aps: {
                "content-available": 1,
              },
            },
          },
        },
      }),
    }
  );

  // حذف التوكنات الميتة (404 = not found, 410 = gone)
  if (res.status === 404 || res.status === 410) {
    try {
      await fetch(
        `${env.SUPABASE_URL}/rest/v1/user_fcm_tokens?token=eq.${encodeURIComponent(token)}`,
        {
          method: "DELETE",
          headers: {
            apikey: env.SUPABASE_SERVICE_ROLE_KEY,
            Authorization: `Bearer ${env.SUPABASE_SERVICE_ROLE_KEY}`,
          },
        }
      );
    } catch (_) {}
  }

  if (!res.ok) {
    const body = await res.text();
    throw new Error(`FCM error ${res.status}: ${body}`);
  }
}

// ─── Google OAuth2 Access Token via Service Account ───────────
async function getGoogleAccessToken(env) {
  const serviceAccount = JSON.parse(env.G_SERVICE_ACCOUNT);
  const now = Math.floor(Date.now() / 1000);

  function toBase64Url(str) {
    return btoa(str)
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=/g, "");
  }

  function pemToBuffer(pem) {
    const b64 = pem.replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
    return Uint8Array.from(atob(b64), (c) => c.charCodeAt(0)).buffer;
  }

  const header = toBase64Url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = toBase64Url(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: "https://www.googleapis.com/auth/firebase.messaging",
      aud: "https://oauth2.googleapis.com/token",
      exp: now + 3600,
      iat: now,
    })
  );

  const signingKey = await crypto.subtle.importKey(
    "pkcs8",
    pemToBuffer(serviceAccount.private_key),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"]
  );

  const signatureBuffer = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    signingKey,
    new TextEncoder().encode(`${header}.${claim}`)
  );

  const signature = toBase64Url(
    String.fromCharCode(...new Uint8Array(signatureBuffer))
  );

  const jwt = `${header}.${claim}.${signature}`;

  const tokenRes = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`,
  });

  if (!tokenRes.ok) {
    throw new Error(`Failed to get access token: ${tokenRes.status}`);
  }

  const { access_token } = await tokenRes.json();
  return access_token;
}
