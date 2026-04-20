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

export function requireAppCheckWhenEnforced<T>(
  request: CallableRequest<T> & AppCheckContext
): void {
  const enforceAppCheck =
    process.env.ENFORCE_APP_CHECK === "true" ||
    process.env.FUNCTIONS_ENFORCE_APP_CHECK === "true";
  if (!enforceAppCheck) {
    return;
  }

  const appId = request.app?.appId?.trim();
  if (!appId) {
    throw new HttpsError(
      "failed-precondition",
      "App attestation required. Please update the app and try again."
    );
  }
}
