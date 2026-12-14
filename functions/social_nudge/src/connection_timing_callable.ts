import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { isFunctionsEmulator } from "./emulator";
import { defineSecret } from "firebase-functions/params";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";

/**
 * Relays anonymous WebRTC connection-timing reports to PostHog so every
 * platform (including Windows, which has no Firebase Analytics) reports into
 * one dashboard. The PostHog key stays server-side, only whitelisted fields
 * are forwarded, and nothing identifying the user or peer is sent.
 */
const POSTHOG_API_KEY = defineSecret("POST_HOG_API_KEY");
const DEFAULT_POSTHOG_HOST = "https://us.i.posthog.com";
const EVENT_NAME = "connect_timing";
const MAX_MS = 120_000;
const MAX_RESTARTS = 20;
const RATE_LIMIT_PER_MINUTE = 60;
const RATE_WINDOW_MS = 60_000;
const POST_TIMEOUT_MS = 5_000;

const ENUMS: Record<string, readonly string[]> = {
  outcome: ["success", "failed", "timeout"],
  route: ["direct", "relay", "unknown"],
  network: ["wifi", "cellular", "ethernet", "unknown"],
  role: ["sender", "receiver"],
  platform: ["android", "ios", "windows", "macos", "linux", "web", "unknown"],
  profile: ["balanced", "lanOptimized", "relayOptimized", "unknown"],
};

const MS_FIELDS = [
  "total_ms",
  "turn_fetch_ms",
  "signaling_ms",
  "ice_ms",
  "dc_open_ms",
  "crypto_ms",
] as const;
const BOOL_FIELDS = ["turn_deadline_missed", "watchdog_fired"] as const;

const recentCalls = new Map<string, number[]>();

export const ReportConnectionTiming = onCall(
  { secrets: [POSTHOG_API_KEY] },
  async (request: CallableRequest<Record<string, unknown>>) => {
    requireAppCheckWhenEnforced(request);
    const uid = requireVerifiedUser(request);
    enforceRateLimit(uid);

    const apiKey = POSTHOG_API_KEY.value();
    // Analytics must not leave the machine during local emulator runs.
    if (!apiKey || isFunctionsEmulator()) {
      return { accepted: false };
    }

    const properties = sanitizeReport(request.data);
    if (!properties) {
      throw new HttpsError("invalid-argument", "Invalid timing report");
    }

    const host = process.env.POSTHOG_HOST || DEFAULT_POSTHOG_HOST;
    try {
      const response = await fetch(`${host}/capture/`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          api_key: apiKey,
          event: EVENT_NAME,
          distinct_id: "zap-anonymous",
          properties: { ...properties, $process_person_profile: false },
        }),
        signal: AbortSignal.timeout(POST_TIMEOUT_MS),
      });
      return { accepted: response.ok };
    } catch {
      // Analytics must never surface errors to the transfer flow.
      return { accepted: false };
    }
  }
);

export function sanitizeReport(
  data: unknown
): Record<string, string | number | boolean> | null {
  if (typeof data !== "object" || data === null) return null;
  const input = data as Record<string, unknown>;
  const out: Record<string, string | number | boolean> = {};

  for (const [key, allowed] of Object.entries(ENUMS)) {
    const value = input[key];
    if (typeof value === "string" && allowed.includes(value)) {
      out[key] = value;
    } else if (key === "outcome") {
      return null;
    }
  }

  if (typeof input.app_version === "string") {
    out.app_version = input.app_version.slice(0, 24);
  }

  for (const key of MS_FIELDS) {
    const value = input[key];
    if (typeof value === "number" && Number.isFinite(value)) {
      out[key] = Math.min(Math.max(Math.round(value), 0), MAX_MS);
    }
  }

  const restarts = input.ice_restarts;
  if (typeof restarts === "number" && Number.isFinite(restarts)) {
    out.ice_restarts = Math.min(Math.max(Math.round(restarts), 0), MAX_RESTARTS);
  }

  for (const key of BOOL_FIELDS) {
    if (typeof input[key] === "boolean") {
      out[key] = input[key] as boolean;
    }
  }

  return out;
}

function enforceRateLimit(uid: string): void {
  const now = Date.now();
  const calls = (recentCalls.get(uid) ?? []).filter(
    (at) => now - at < RATE_WINDOW_MS
  );
  if (calls.length >= RATE_LIMIT_PER_MINUTE) {
    throw new HttpsError("resource-exhausted", "Too many timing reports");
  }
  calls.push(now);
  recentCalls.set(uid, calls);
}

export function resetConnectionTimingRateLimit(): void {
  recentCalls.clear();
}
