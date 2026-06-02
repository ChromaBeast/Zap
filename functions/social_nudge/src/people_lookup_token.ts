import { createHmac, timingSafeEqual } from "crypto";
import { defineSecret } from "firebase-functions/params";
import { HttpsError } from "firebase-functions/v2/https";

export const PEOPLE_LOOKUP_TOKEN_SECRET = defineSecret(
  "ZAP_LOOKUP_TOKEN_SECRET"
);

const LOOKUP_TOKEN_VERSION = "v1";
const LOOKUP_TOKEN_TTL_MS = 10 * 60 * 1000;

interface LookupTokenPayload {
  v: string;
  requesterUid: string;
  targetUid: string;
  email: string;
  iat: number;
  exp: number;
}

export function createPeopleLookupToken(options: {
  requesterUid: string;
  targetUid: string;
  email: string;
  now?: number;
}): string {
  const secret = PEOPLE_LOOKUP_TOKEN_SECRET.value();
  if (!secret) {
    throw new HttpsError(
      "failed-precondition",
      "People lookup token secret is not configured"
    );
  }

  const now = options.now ?? Date.now();
  const payload: LookupTokenPayload = {
    v: LOOKUP_TOKEN_VERSION,
    requesterUid: options.requesterUid,
    targetUid: options.targetUid,
    email: options.email,
    iat: now,
    exp: now + LOOKUP_TOKEN_TTL_MS,
  };
  const encodedPayload = Buffer.from(JSON.stringify(payload), "utf8").toString(
    "base64url"
  );
  const signature = signPayload(encodedPayload, secret);
  return `${encodedPayload}.${signature}`;
}

export function verifyPeopleLookupToken(options: {
  token: string;
  requesterUid: string;
  now?: number;
}): { targetUid: string; email: string } {
  const token = options.token?.trim() ?? "";
  const secret = PEOPLE_LOOKUP_TOKEN_SECRET.value();
  if (!secret) {
    throw new HttpsError(
      "failed-precondition",
      "People lookup token secret is not configured"
    );
  }
  if (!token.includes(".")) {
    throw new HttpsError("invalid-argument", "Invalid lookup token");
  }

  const [encodedPayload, signature] = token.split(".", 2);
  const expectedSignature = signPayload(encodedPayload, secret);
  const expectedBytes = Buffer.from(expectedSignature, "utf8");
  const actualBytes = Buffer.from(signature, "utf8");
  if (
    expectedBytes.length !== actualBytes.length ||
    !timingSafeEqual(expectedBytes, actualBytes)
  ) {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }

  let payload: LookupTokenPayload;
  try {
    payload = JSON.parse(
      Buffer.from(encodedPayload, "base64url").toString("utf8")
    ) as LookupTokenPayload;
  } catch {
    throw new HttpsError("invalid-argument", "Invalid lookup token");
  }

  const now = options.now ?? Date.now();
  if (payload.v !== LOOKUP_TOKEN_VERSION) {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }
  if (payload.requesterUid !== options.requesterUid) {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }
  if (typeof payload.exp !== "number" || now > payload.exp) {
    throw new HttpsError("deadline-exceeded", "Lookup token expired");
  }
  if (!payload.targetUid || !payload.email) {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }

  return {
    targetUid: payload.targetUid,
    email: payload.email,
  };
}

function signPayload(payload: string, secret: string): string {
  return createHmac("sha256", secret).update(payload).digest("base64url");
}
