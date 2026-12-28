import { createHash, timingSafeEqual } from "crypto";

import { normalizeNetworkScope } from "./network_scope";

// Control characters are refused too: the export script prints addresses to a
// terminal, which would act on them.
const EMAIL_PATTERN = /^[^\s@\u0000-\u001f\u007f-\u009f]+@[^\s@\u0000-\u001f\u007f-\u009f]+\.[^\s@\u0000-\u001f\u007f-\u009f]{2,}$/;
const MAX_EMAIL_LENGTH = 254;

export function normalizeAlphaEmail(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const email = value.trim().toLowerCase();
  if (email.length === 0 || email.length > MAX_EMAIL_LENGTH) return null;
  return EMAIL_PATTERN.test(email) ? email : null;
}

export function alphaSignupDocId(email: string): string {
  return createHash("sha256").update(email).digest("hex");
}

/** One bucket per IPv4 address or IPv6 /64, which is what one caller holds. */
export function alphaRateBucketId(ip: string): string {
  const scope = normalizeNetworkScope(ip) ?? (ip || "unknown");
  return createHash("sha256").update(scope).digest("hex");
}

type HeaderValue = string | string[] | undefined;

function headerText(value: HeaderValue): string {
  return Array.isArray(value) ? value.join(",") : value ?? "";
}

function sameSecret(a: string, b: string): boolean {
  const left = createHash("sha256").update(a).digest();
  const right = createHash("sha256").update(b).digest();
  return timingSafeEqual(left, right);
}

/** Whether the website's own proxy sent this, going by the shared secret. */
export function isVouchedByProxy(
  headers: Record<string, HeaderValue>,
  proxySecret: string | undefined
): boolean {
  const offered = headerText(headers["x-zap-proxy-secret"]);
  return Boolean(proxySecret && offered && sameSecret(offered, proxySecret));
}

/**
 * The address to rate-limit a signup by. Google's front end appends the
 * address it saw to X-Forwarded-For, so only the last hop is trustworthy.
 * The website's own proxy may vouch for its visitor's address, but only with
 * the shared proxy secret.
 */
export function alphaClientAddress(
  headers: Record<string, HeaderValue>,
  fallbackIp: string | undefined,
  proxySecret: string | undefined
): string {
  const vouched = headerText(headers["x-zap-client-ip"]).trim();
  if (vouched && isVouchedByProxy(headers, proxySecret)) {
    return vouched;
  }
  const lastHop = headerText(headers["x-forwarded-for"])
    .split(",")
    .map((entry) => entry.trim())
    .filter(Boolean)
    .pop();
  return lastHop ?? fallbackIp ?? "";
}
