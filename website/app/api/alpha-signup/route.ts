import { siteUrl } from "@/lib/seo";
import { createVisitorLimit } from "@/lib/signup-limit";

const UPSTREAM = process.env.ALPHA_SIGNUP_URL ?? "https://us-central1-zap-by-sheersh.cloudfunctions.net/alphaSignup";
const MAX_BODY_BYTES = 2048;
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

/** Well below the function's 10 an hour, which all visitors share when the secret is missing. */
const allowUnvouchedVisitor = createVisitorLimit(3);

let warnedMissingSecret = false;

function allowedOrigins(request: Request): Set<string> {
  const origins = new Set<string>([new URL(siteUrl).origin]);
  // Preview deployments and local development post from their own host.
  for (const host of [process.env.VERCEL_URL, process.env.VERCEL_BRANCH_URL]) {
    if (host) origins.add(`https://${host}`);
  }
  if (process.env.NODE_ENV !== "production") {
    origins.add(new URL(request.url).origin);
  }
  return origins;
}

/** Browsers always send Origin (and Sec-Fetch-Site) on a cross-origin or same-origin POST, so a missing Origin is rejected. */
function isSameOrigin(request: Request): boolean {
  const site = request.headers.get("sec-fetch-site");
  if (site && site !== "same-origin") return false;
  const origin = request.headers.get("origin");
  return origin !== null && allowedOrigins(request).has(origin);
}

function fail(error: string, status: number) {
  return Response.json({ error }, { status, headers: { "Cache-Control": "no-store" } });
}

export async function POST(request: Request) {
  if (!isSameOrigin(request)) return fail("forbidden", 403);

  const contentType = request.headers.get("content-type") ?? "";
  if (!/^application\/json\s*(;|$)/i.test(contentType)) return fail("unsupported-media-type", 415);

  let body: unknown;
  try {
    const text = await request.text();
    if (text.length > MAX_BODY_BYTES) return fail("invalid-request", 400);
    body = JSON.parse(text);
  } catch {
    return fail("invalid-request", 400);
  }

  const fields =
    typeof body === "object" && body !== null && !Array.isArray(body)
      ? (body as Record<string, unknown>)
      : {};
  if (fields.consent !== true) return fail("invalid-request", 400);
  const raw = fields.email;
  const email = typeof raw === "string" ? raw.trim() : "";
  if (email.length === 0 || email.length > 254 || !EMAIL_RE.test(email)) {
    return fail("invalid-request", 400);
  }

  // The hosting platform sets these from the connection, so they name the
  // real visitor. The function only trusts them alongside the shared secret;
  // without it, the function rate-limits by this server's own address,
  // so one visitor is limited here before they can use up that shared count.
  const visitor =
    request.headers.get("x-real-ip") ??
    request.headers.get("x-forwarded-for")?.split(",")[0]?.trim();
  const secret = process.env.ALPHA_SIGNUP_PROXY_SECRET;
  if (!secret && process.env.NODE_ENV === "production" && !warnedMissingSecret) {
    warnedMissingSecret = true;
    console.error(
      "alpha-signup: ALPHA_SIGNUP_PROXY_SECRET is not set; the upstream function will rate-limit all visitors by this server's address.",
    );
  }
  if (!secret && visitor && !allowUnvouchedVisitor(visitor)) return fail("rate-limited", 429);

  try {
    const res = await fetch(UPSTREAM, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        ...(secret && visitor
          ? { "X-Zap-Client-Ip": visitor, "X-Zap-Proxy-Secret": secret }
          : {}),
      },
      body: JSON.stringify({ email }),
      cache: "no-store",
      signal: AbortSignal.timeout(8000),
    });
    if (res.ok) return Response.json({ ok: true }, { headers: { "Cache-Control": "no-store" } });
    if (res.status === 429) return fail("rate-limited", 429);
    if (res.status === 400) return fail("invalid-request", 400);
    return fail("unavailable", 502);
  } catch {
    return fail("unavailable", 502);
  }
}
