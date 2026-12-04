import * as admin from "firebase-admin";
import { HttpsError } from "firebase-functions/v2/https";

const NUDGE_RATE_WINDOW_MS = 60 * 1000;
const NUDGE_RATE_MAX = 6;
export const MAX_NUDGE_FILENAME_LENGTH = 120;

/** Caps how often one sender can push a nudge to one recipient. */
export async function enforceNudgeRateLimit(
  senderUid: string,
  recipientUid: string,
  now: number = Date.now()
): Promise<void> {
  const ref = admin.database().ref(`social_nudge_rate/${senderUid}/${recipientUid}`);
  let blocked = false;
  const result = await ref.transaction((current: any) => {
    const windowStart =
      typeof current?.windowStart === "number" ? current.windowStart : 0;
    const count = typeof current?.count === "number" ? current.count : 0;
    if (!windowStart || now - windowStart > NUDGE_RATE_WINDOW_MS) {
      return { windowStart: now, count: 1 };
    }
    if (count >= NUDGE_RATE_MAX) {
      blocked = true;
      return;
    }
    return { windowStart, count: count + 1 };
  });
  if (blocked || !result.committed) {
    throw new HttpsError(
      "resource-exhausted",
      "Too many notifications. Please wait and try again."
    );
  }
}

/**
 * A friend nudge must point at a pending request this sender made, and its
 * text comes from that request, not from the caller.
 */
export async function pendingRequestFileName(
  senderUid: string,
  recipientUid: string,
  requestId: string | undefined
): Promise<string> {
  if (!requestId || typeof requestId !== "string" || requestId.includes("/")) {
    throw new HttpsError("invalid-argument", "requestId is required");
  }
  const snapshot = await admin
    .database()
    .ref(`users/${recipientUid}/transfer_requests/${requestId}`)
    .get();
  const request = snapshot.val() as
    | { senderId?: unknown; status?: unknown; fileName?: unknown }
    | null;
  if (!request || request.senderId !== senderUid || request.status !== "pending") {
    throw new HttpsError(
      "failed-precondition",
      "There is no pending request to notify about"
    );
  }
  return typeof request.fileName === "string" ? request.fileName : "";
}

export function clampNudgeFilename(filename: string): string {
  const trimmed = filename.trim();
  return trimmed.length <= MAX_NUDGE_FILENAME_LENGTH
    ? trimmed
    : `${trimmed.slice(0, MAX_NUDGE_FILENAME_LENGTH - 1)}…`;
}
