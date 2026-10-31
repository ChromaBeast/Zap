const UPSTREAM = process.env.ALPHA_SIGNUP_URL ?? "https://us-central1-zap-by-sheersh.cloudfunctions.net/alphaSignup";

export async function POST(request: Request) {
  let body: unknown;
  try {
    body = await request.json();
  } catch {
    return Response.json({ error: "invalid-request" }, { status: 400 });
  }

  const forwarded = request.headers.get("x-forwarded-for");
  try {
    const res = await fetch(UPSTREAM, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        ...(forwarded ? { "X-Forwarded-For": forwarded } : {}),
      },
      body: JSON.stringify(body),
      cache: "no-store",
    });
    return Response.json(await res.json().catch(() => ({})), { status: res.status });
  } catch {
    return Response.json({ error: "unavailable" }, { status: 502 });
  }
}
