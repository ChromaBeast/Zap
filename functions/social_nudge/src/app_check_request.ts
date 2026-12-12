import * as admin from "firebase-admin";

import { appCheckMode } from "./auth_guard";

type HeaderValue = string | string[] | undefined;

interface AppCheckRequestLike {
  headers: Record<string, HeaderValue>;
}

/**
 * App Check monitoring for plain HTTP endpoints (onRequest has no built-in
 * verification). It only logs and never rejects, even when APP_CHECK_MODE is
 * `enforce`: the public website reaches these endpoints through a proxy that
 * has no App Check token, and web/desktop clients cannot attest.
 */
export async function monitorAppCheckRequest(
  req: AppCheckRequestLike,
  endpoint: string,
  verify: (token: string) => Promise<unknown> = (token) =>
    admin.appCheck().verifyToken(token)
): Promise<void> {
  if (appCheckMode() === "off") return;
  const raw = req.headers["x-firebase-appcheck"];
  const token = (Array.isArray(raw) ? raw[0] : raw)?.trim();
  if (!token) {
    console.warn("app_check_missing", { endpoint });
    return;
  }
  try {
    await verify(token);
  } catch (error) {
    console.warn("app_check_invalid", { endpoint, error: String(error) });
  }
}
