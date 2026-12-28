import * as admin from "firebase-admin";
import { HttpsError } from "firebase-functions/v2/https";

import {
  enforceCallableRateLimit,
  PEOPLE_LOOKUP_DAILY_WINDOWS,
} from "./callable_rate_limit";

const LOOKUP_RATE_WINDOW_MS = 60 * 1000;
const LOOKUP_RATE_MAX = 30;

export async function enforcePeopleLookupRateLimit(options: {
  requesterUid: string;
}): Promise<void> {
  // One per-requester bucket prevents bypassing the limit by changing prefixes.
  const ref = admin
    .database()
    .ref(
      `people_lookup_rate/${normalizeBucket(options.requesterUid)}`
    );
  const now = Date.now();
  let blocked = false;

  const result = await ref.transaction((current: any) => {
    const windowStart =
      typeof current?.windowStart === "number" ? current.windowStart : 0;
    const count = typeof current?.count === "number" ? current.count : 0;

    if (!windowStart || now - windowStart > LOOKUP_RATE_WINDOW_MS) {
      return {
        windowStart: now,
        count: 1,
        lastLookupAt: now,
      };
    }

    if (count >= LOOKUP_RATE_MAX) {
      blocked = true;
      return;
    }

    return {
      windowStart,
      count: count + 1,
      lastLookupAt: now,
    };
  });

  if (blocked || !result.committed) {
    throw new HttpsError(
      "resource-exhausted",
      "Too many lookups. Please wait and try again."
    );
  }
  // Without a longer window, 30 a minute adds up to 43,200 addresses a day.
  await enforceCallableRateLimit({
    uid: options.requesterUid,
    bucket: "people_lookup",
    windows: PEOPLE_LOOKUP_DAILY_WINDOWS,
  });
}

function normalizeBucket(value: string): string {
  const trimmed = value.trim().toLowerCase();
  if (trimmed.length === 0) return "unknown";
  return Buffer.from(trimmed).toString("base64url");
}
