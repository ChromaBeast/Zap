import * as admin from "firebase-admin";
import { HttpsError } from "firebase-functions/v2/https";

const MINUTE_MS = 60 * 1000;
const HOUR_MS = 60 * MINUTE_MS;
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

const TRY_LATER = "Too many requests. Please wait a moment and try again.";
const TRY_TOMORROW = "You've reached today's limit. Please try again tomorrow.";

function minuteWindow(max: number, message = TRY_LATER): RateWindow {
  return { id: "minute", windowMs: MINUTE_MS, max, message };
}

function hourWindow(max: number, message = TRY_LATER): RateWindow {
  return { id: "hour", windowMs: HOUR_MS, max, message };
}

function dayWindow(max: number, message = TRY_TOMORROW): RateWindow {
  return { id: "day", windowMs: DAY_MS, max, message };
}

/** Every new session, whatever authorizes it. */
export const TRANSFER_SESSION_CREATE_WINDOWS: readonly RateWindow[] = [
  minuteWindow(60),
  dayWindow(1000),
];

/**
 * Keepalive and cancel. The app keeps every file of a batch alive on its own,
 * so a large batch makes many calls at once; this only stops a runaway loop.
 */
export const TRANSFER_SESSION_TOUCH_WINDOWS: readonly RateWindow[] = [
  minuteWindow(600),
];

/** On top of the per-recipient limit in transfer_request_create.ts. */
export const TRANSFER_REQUEST_CREATE_WINDOWS: readonly RateWindow[] = [
  dayWindow(300),
];

export const TRANSFER_REQUEST_RESPOND_WINDOWS: readonly RateWindow[] = [
  minuteWindow(120),
];

/** On top of the 30 per minute in people_lookup_rate_limit.ts. */
export const PEOPLE_LOOKUP_DAILY_WINDOWS: readonly RateWindow[] = [
  dayWindow(500),
];

/** On top of the ten-minute limit in turn_credentials_callable.ts. */
export const TURN_CREDENTIALS_DAILY_WINDOWS: readonly RateWindow[] = [
  dayWindow(200),
];

export const CONNECTION_TIMING_WINDOWS: readonly RateWindow[] = [
  minuteWindow(60),
  dayWindow(1000),
];

export const DATA_EXPORT_WINDOWS: readonly RateWindow[] = [
  hourWindow(5),
  dayWindow(10),
];

export const ACCOUNT_DELETE_WINDOWS: readonly RateWindow[] = [
  hourWindow(10),
];
