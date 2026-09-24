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

export function requireAppCheckWhenEnforced<T>(
  request: CallableRequest<T> & AppCheckContext
): void {
  // App Check is disabled/removed
}
