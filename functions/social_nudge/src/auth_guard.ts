import { HttpsError, type CallableRequest } from "firebase-functions/v2/https";

interface AuthTokenClaims {
  email_verified?: boolean;
  firebase?: {
    sign_in_provider?: string;
  };
}

interface AppCheckContext {
  app?: {
    appId?: string;
  };
}

export function requireVerifiedUser<T>(request: CallableRequest<T>): string {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated");
  }

  const token = (request.auth.token ?? {}) as AuthTokenClaims;
  if (token.firebase?.sign_in_provider === "anonymous") {
    throw new HttpsError(
      "failed-precondition",
      "Please sign in with a verified email address to continue."
    );
  }

  if (token.email_verified !== true) {
    throw new HttpsError(
      "failed-precondition",
      "Please verify your email address to continue."
    );
  }

  return request.auth.uid;
}

export function requireAuthenticatedUser<T>(request: CallableRequest<T>): string {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated");
  }

  const token = (request.auth.token ?? {}) as AuthTokenClaims;
  if (token.firebase?.sign_in_provider === "anonymous") {
    throw new HttpsError(
      "failed-precondition",
      "Please create an account to claim a handle."
    );
  }

  return request.auth.uid;
}

export type AppCheckMode = "off" | "monitor" | "enforce";

/**
 * Rollout switch for App Check, read from the APP_CHECK_MODE env var:
 * - off (default): no checks.
 * - monitor: log callers that arrive without a valid App Check token.
 * - enforce: reject callers without a valid token.
 *
 * Windows, macOS and web clients cannot attest yet, so only move to
 * `enforce` once those clients are exempted or have a provider.
 */
export function appCheckMode(): AppCheckMode {
  const raw = (process.env.APP_CHECK_MODE ?? "off").trim().toLowerCase();
  return raw === "monitor" || raw === "enforce" ? raw : "off";
}

export function requireAppCheckWhenEnforced<T>(
  request: CallableRequest<T> & AppCheckContext
): void {
  const mode = appCheckMode();
  if (mode === "off" || request.app?.appId) {
    return;
  }

  if (mode === "monitor") {
    console.warn("app_check_missing", { uid: request.auth?.uid ?? null });
    return;
  }

  throw new HttpsError(
    "failed-precondition",
    "App verification failed. Please update the app and try again."
  );
}
