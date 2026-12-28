import { createHmac } from "crypto";
import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import {
  enforceCallableRateLimit,
  TURN_CREDENTIALS_DAILY_WINDOWS,
} from "./callable_rate_limit";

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
// Kept short so a leaked credential stops working soon. Older clients that
// ask for longer get this maximum rather than an error.
export const MAX_TTL_SECONDS = 2 * 60 * 60;
const RATE_WINDOW_MS = 10 * 60 * 1000;
export const RATE_MAX = 30;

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

    // Not tied to a live session: the app fetches credentials before it opens
    // one. Coturn limits relay use per uid (docs/release_and_ops.md#turn).
    await enforceTurnRateLimit(uid);
    await enforceCallableRateLimit({
      uid,
      bucket: "turn_credentials",
      windows: TURN_CREDENTIALS_DAILY_WINDOWS,
    });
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

  if (ttlSeconds < MIN_TTL_SECONDS) {
    throw new HttpsError(
      "invalid-argument",
      `ttlSeconds must be at least ${MIN_TTL_SECONDS}`
    );
  }

  return Math.min(ttlSeconds, MAX_TTL_SECONDS);
}

function createTurnCredential(username: string, sharedSecret: string): string {
  return createHmac("sha1", sharedSecret).update(username).digest("base64");
}

/** Caps how many relay credentials one account can mint. */
async function enforceTurnRateLimit(uid: string): Promise<void> {
  const ref = admin.database().ref(`turn_credentials_rate/${uid}`);
  const now = Date.now();
  let blocked = false;
  const result = await ref.transaction((current: any) => {
    const windowStart =
      typeof current?.windowStart === "number" ? current.windowStart : 0;
    const count = typeof current?.count === "number" ? current.count : 0;
    if (!windowStart || now - windowStart > RATE_WINDOW_MS) {
      return { windowStart: now, count: 1 };
    }
    if (count >= RATE_MAX) {
      blocked = true;
      return;
    }
    return { windowStart, count: count + 1 };
  });
  if (blocked || !result.committed) {
    throw new HttpsError(
      "resource-exhausted",
      "Too many relay requests. Please wait and try again."
    );
  }
}
