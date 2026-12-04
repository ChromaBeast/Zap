const UPSTREAM = process.env.ALPHA_SIGNUP_URL ?? "https://us-central1-zap-by-sheersh.cloudfunctions.net/alphaSignup";

export async function POST(request: Request) {
  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return Response.json({ error: "invalid-request" }, { status: 400 });
  }

  // The hosting platform sets these from the connection, so they name the
  // real visitor. The function only trusts them alongside the shared secret;
  // without it, the function rate-limits by this server's own address.
  const visitor =
    request.headers.get("x-real-ip") ??
    request.headers.get("x-forwarded-for")?.split(",")[0]?.trim();
  const secret = process.env.ALPHA_SIGNUP_PROXY_SECRET;
  try {
    const res = await fetch(UPSTREAM, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        ...(secret && visitor
          ? { "X-Zap-Client-Ip": visitor, "X-Zap-Proxy-Secret": secret }
          : {}),
      },
      body: JSON.stringify(body),
      cache: "no-store",
    });
    return Response.json(await res.json().catch(() => ({})), { status: res.status });
  } catch {
    return Response.json({ error: "unavailable" }, { status: 502 });
  }
}
