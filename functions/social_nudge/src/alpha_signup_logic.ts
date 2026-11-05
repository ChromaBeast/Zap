import { createHash } from "crypto";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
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

export function alphaRateBucketId(ip: string): string {
  return createHash("sha256").update(ip || "unknown").digest("hex");
}
