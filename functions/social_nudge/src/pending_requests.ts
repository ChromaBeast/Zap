import type { database } from "firebase-admin";
import { HttpsError } from "firebase-functions/v2/https";

import { PENDING_REQUEST_TTL_MS } from "./transfer_session_cleanup";

/** Unanswered requests one sender may have waiting with one person. */
export const MAX_PENDING_PER_RECIPIENT = 30;
/** A request this new may not be written yet, so it counts as waiting. */
const SETTLING_MS = 60 * 1000;

interface Reservation {
  db: database.Database;
  senderId: string;
  recipientUid: string;
  requestId: string;
}

/**
 * Takes one of the sender's places in the recipient's inbox, or refuses. The
 * ids it handed out sit beside the pair's rate counter, which only functions
 * can write and which the sweeper removes a day after the last request. So the
 * check is one transaction, and never reads the requests themselves.
 *
 * Clients answer and delete requests without a function, so ids are only
 * looked up, and the answered ones dropped, when the list is full.
 */
export async function reservePendingRequest(
  options: Reservation,
): Promise<void> {
  const { db, senderId, recipientUid, requestId } = options;
  const ref = db.ref(
    `transfer_request_rate/${senderId}/${recipientUid}/pending`,
  );
  if (await reserve(ref, requestId, new Set())) return;
  const settled = await settledRequests(db, recipientUid, ref);
  if (settled.size > 0 && (await reserve(ref, requestId, settled))) return;
  throw new HttpsError(
    "resource-exhausted",
    "This person has many requests from you waiting. Please try again later.",
  );
}

/** Reserved ids and when; past the TTL the sweeper has removed the request. */
function waitingEntries(value: unknown): Array<[string, number]> {
  const cutoff = Date.now() - PENDING_REQUEST_TTL_MS;
  return Object.entries((value ?? {}) as Record<string, unknown>).filter(
    (entry): entry is [string, number] =>
      typeof entry[1] === "number" && entry[1] > cutoff,
  );
}

async function reserve(
  ref: database.Reference,
  requestId: string,
  settled: ReadonlySet<string>,
): Promise<boolean> {
  const result = await ref.transaction((current: unknown) => {
    const waiting = waitingEntries(current).filter(([id]) => !settled.has(id));
    if (waiting.length >= MAX_PENDING_PER_RECIPIENT) return undefined;
    return { ...Object.fromEntries(waiting), [requestId]: Date.now() };
  });
  return result.committed;
}

/** The reserved ids whose request was answered or is gone. */
async function settledRequests(
  db: database.Database,
  recipientUid: string,
  ref: database.Reference,
): Promise<Set<string>> {
  const settledBefore = Date.now() - SETTLING_MS;
  const ids = waitingEntries((await ref.get()).val())
    .filter(([, reservedAt]) => reservedAt < settledBefore)
    .map(([id]) => id);
  const statuses = await Promise.all(
    ids.map((id) =>
      db.ref(`users/${recipientUid}/transfer_requests/${id}/status`).get(),
    ),
  );
  return new Set(ids.filter((_id, i) => statuses[i].val() !== "pending"));
}
