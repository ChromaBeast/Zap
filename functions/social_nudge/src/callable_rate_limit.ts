import * as admin from "firebase-admin";
import { HttpsError } from "firebase-functions/v2/https";

const MINUTE_MS = 60 * 1000;
const DAY_MS = 24 * 60 * 60 * 1000;

export interface RateWindow {
  /** Short stable id, used as the RTDB child name. */
  id: string;
  windowMs: number;
  max: number;
  /** Shown to the caller when this window is exhausted. */
  message: string;
}

/**
 * Per-user fixed-window limits kept under `callable_rate/{uid}/{bucket}/{id}`.
 * The uid sits directly under the root so account deletion can clear it.
 * Windows are checked in order; each call that passes one counts against it,
 * so list the shortest window first.
 */
export async function enforceCallableRateLimit(options: {
  uid: string;
  bucket: string;
  windows: readonly RateWindow[];
}): Promise<void> {
  const database = admin.database();
  const now = Date.now();
  for (const window of options.windows) {
    let blocked = false;
    const ref = database.ref(
      `callable_rate/${options.uid}/${options.bucket}/${window.id}`
    );
    const result = await ref.transaction((current: any) => {
      const start =
        typeof current?.windowStart === "number" ? current.windowStart : 0;
      const count = typeof current?.count === "number" ? current.count : 0;
      if (!start || now - start > window.windowMs) {
        return { windowStart: now, count: 1 };
      }
      if (count >= window.max) {
        blocked = true;
        return;
      }
      return { windowStart: start, count: count + 1 };
    });
    if (blocked || !result.committed) {
      throw new HttpsError("resource-exhausted", window.message);
    }
  }
}

export const FRIEND_REQUEST_SEND_BURST_MAX = 10;
export const FRIEND_REQUEST_SEND_DAILY_MAX = 50;
export const FRIEND_REQUEST_PENDING_MAX = 100;

export const FRIEND_REQUEST_SEND_WINDOWS: readonly RateWindow[] = [
  {
    id: "minute",
    windowMs: MINUTE_MS,
    max: FRIEND_REQUEST_SEND_BURST_MAX,
    message: "You're sending friend requests too quickly. Please wait a minute.",
  },
  {
    id: "day",
    windowMs: DAY_MS,
    max: FRIEND_REQUEST_SEND_DAILY_MAX,
    message:
      "You've reached today's friend request limit. Please try again tomorrow.",
  },
];

/** Accept, remove and block each get 30 calls per minute per user. */
export const FRIEND_ACTION_MAX_PER_MINUTE = 30;

export function friendActionWindows(action: string): readonly RateWindow[] {
  return [
    {
      id: "minute",
      windowMs: MINUTE_MS,
      max: FRIEND_ACTION_MAX_PER_MINUTE,
      message: `Too many ${action} requests. Please wait a moment and try again.`,
    },
  ];
}

export const HANDLE_CLAIM_WINDOWS: readonly RateWindow[] = [
  {
    id: "minute",
    windowMs: MINUTE_MS,
    max: 5,
    message: "Too many handle changes. Please wait a minute and try again.",
  },
  {
    id: "day",
    windowMs: DAY_MS,
    max: 20,
    message: "You've changed your handle too many times today. Try again tomorrow.",
  },
];
