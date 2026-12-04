import { createHmac } from "crypto";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";

interface TurnCredentialsRequest {
  ttlSeconds?: number;
}

interface TurnCredentialsResponse {
  username: string;
  credential: string;
  ttlSeconds: number;
  expiresAt: number;
}

const TURN_SHARED_SECRET = defineSecret("Zap_Turn_secret");
const DEFAULT_TTL_SECONDS = 60 * 60;
const MIN_TTL_SECONDS = 60;
const MAX_TTL_SECONDS = 6 * 60 * 60;

export const GetTurnCredentials = onCall(
  { secrets: [TURN_SHARED_SECRET] },
  async (request: CallableRequest<TurnCredentialsRequest>) => {
    requireAppCheckWhenEnforced(request);
    const uid = requireVerifiedUser(request);

    const sharedSecret = TURN_SHARED_SECRET.value();
    if (!sharedSecret) {
      throw new HttpsError(
        "failed-precondition",
        "TURN shared secret is not configured"
      );
    }

    const ttlSeconds = normalizeTtlSeconds(request.data?.ttlSeconds);
    const expiresAt = Math.floor(Date.now() / 1000) + ttlSeconds;
    const username = `${expiresAt}:${uid}`;
    const credential = createTurnCredential(username, sharedSecret);

    const response: TurnCredentialsResponse = {
      username,
      credential,
      ttlSeconds,
      expiresAt: expiresAt * 1000,
    };

    return response;
  }
);

function normalizeTtlSeconds(ttlSeconds: number | undefined): number {
  if (ttlSeconds === undefined) {
    return DEFAULT_TTL_SECONDS;
  }

  if (!Number.isInteger(ttlSeconds)) {
    throw new HttpsError(
      "invalid-argument",
      "ttlSeconds must be an integer"
    );
  }

  if (ttlSeconds < MIN_TTL_SECONDS || ttlSeconds > MAX_TTL_SECONDS) {
    throw new HttpsError(
      "invalid-argument",
      `ttlSeconds must be between ${MIN_TTL_SECONDS} and ${MAX_TTL_SECONDS}`
    );
  }

  return ttlSeconds;
}

function createTurnCredential(username: string, sharedSecret: string): string {
  return createHmac("sha1", sharedSecret).update(username).digest("base64");
}

