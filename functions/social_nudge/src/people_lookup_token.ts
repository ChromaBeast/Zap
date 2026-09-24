import {
  createCipheriv,
  createDecipheriv,
  createHash,
  createHmac,
  randomBytes,
  timingSafeEqual,
} from "crypto";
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
  email?: string;
  discovery?: "handle" | "email";
  iat: number;
  exp: number;
}

export function createPeopleLookupToken(options: {
  requesterUid: string;
  targetUid: string;
  email?: string;
  discovery?: "handle" | "email";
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
    v: "v2",
    requesterUid: options.requesterUid,
    targetUid: options.targetUid,
    ...(options.discovery ? { discovery: options.discovery } : {}),
    iat: now,
    exp: now + LOOKUP_TOKEN_TTL_MS,
  };
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", deriveKey(secret), iv);
  const encrypted = Buffer.concat([
    cipher.update(JSON.stringify(payload), "utf8"),
    cipher.final(),
  ]);
  return [
    "v2",
    iv.toString("base64url"),
    encrypted.toString("base64url"),
    cipher.getAuthTag().toString("base64url"),
  ].join(".");
}

export function verifyPeopleLookupToken(options: {
  token: string;
  requesterUid: string;
  now?: number;
}): {
  targetUid: string;
  email?: string;
  discovery?: "handle" | "email";
} {
  const token = options.token?.trim() ?? "";
  const secret = PEOPLE_LOOKUP_TOKEN_SECRET.value();
  if (!secret) {
    throw new HttpsError(
      "failed-precondition",
      "People lookup token secret is not configured"
    );
  }
  let payload: LookupTokenPayload;
  try {
    if (token.startsWith("v2.")) {
      const [version, encodedIv, encodedBody, encodedTag, extra] =
        token.split(".");
      if (
        version !== "v2" ||
        !encodedIv ||
        !encodedBody ||
        !encodedTag ||
        extra != null
      ) {
        throw new Error("Malformed token");
      }
      const decipher = createDecipheriv(
        "aes-256-gcm",
        deriveKey(secret),
        Buffer.from(encodedIv, "base64url")
      );
      decipher.setAuthTag(Buffer.from(encodedTag, "base64url"));
      const decoded = Buffer.concat([
        decipher.update(Buffer.from(encodedBody, "base64url")),
        decipher.final(),
      ]).toString("utf8");
      payload = JSON.parse(decoded) as LookupTokenPayload;
    } else {
      // Accept existing v1 signed tokens until their ten-minute expiry.
      const [encodedPayload, signature, extra] = token.split(".");
      if (!encodedPayload || !signature || extra != null) {
        throw new Error("Malformed token");
      }
      const expectedSignature = signPayload(encodedPayload, secret);
      const expectedBytes = Buffer.from(expectedSignature, "utf8");
      const actualBytes = Buffer.from(signature, "utf8");
      if (
        expectedBytes.length !== actualBytes.length ||
        !timingSafeEqual(expectedBytes, actualBytes)
      ) {
        throw new HttpsError("permission-denied", "Invalid lookup token");
      }
      payload = JSON.parse(
        Buffer.from(encodedPayload, "base64url").toString("utf8")
      ) as LookupTokenPayload;
    }
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    throw new HttpsError("invalid-argument", "Invalid lookup token");
  }

  const now = options.now ?? Date.now();
  if (payload.v !== LOOKUP_TOKEN_VERSION && payload.v !== "v2") {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }
  if (payload.requesterUid !== options.requesterUid) {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }
  if (typeof payload.exp !== "number" || now >= payload.exp) {
    throw new HttpsError("deadline-exceeded", "Lookup token expired");
  }
  if (!payload.targetUid) {
    throw new HttpsError("permission-denied", "Invalid lookup token");
  }

  return {
    targetUid: payload.targetUid,
    ...(typeof payload.email === "string" ? { email: payload.email } : {}),
    ...(payload.discovery ? { discovery: payload.discovery } : {}),
  };
}

function signPayload(payload: string, secret: string): string {
  return createHmac("sha256", secret).update(payload).digest("base64url");
}

function deriveKey(secret: string): Buffer {
  return createHash("sha256").update(secret).digest();
}
