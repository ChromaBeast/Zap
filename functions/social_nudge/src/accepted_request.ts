import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";
import { HttpsError } from "firebase-functions/v2/https";

interface AcceptedRequest {
  status?: unknown;
  senderId?: unknown;
  acceptedDeviceId?: unknown;
  expiresAt?: unknown;
  acceptedSenderTransferIds?: unknown;
  senderTransferId?: unknown;
  sessionId?: unknown;
}

interface ClaimOptions {
  db: admin.database.Database;
  senderId: string;
  recipientUid: string;
  recipientDeviceId: string;
  friendRequestId: string;
  sessionId: string;
}

/**
 * Turns one acceptance into one session: the recipient's device treats a
 * session made from an accepted request as already approved, so the request
 * must be recent and is marked with the only session it may open. Returns the
 * transfer ids the recipient accepted.
 */
export async function claimAcceptedRequest(
  options: ClaimOptions,
): Promise<string[]> {
  const { db, sessionId, friendRequestId, recipientUid } = options;
  const ref = db.ref(
    `users/${recipientUid}/transfer_requests/${friendRequestId}`,
  );
  let refusal: HttpsError | null = null;
  const result = await ref.transaction((current: AcceptedRequest | null) => {
    refusal = null;
    // The first run may see null before the server's value has arrived.
    if (current === null) return current;
    refusal = refusalFor(current, options, Date.now());
    return refusal ? undefined : { ...current, sessionId };
  });
  if (refusal) throw refusal;
  const accepted = result.snapshot.val() as AcceptedRequest | null;
  if (!result.committed || !accepted) {
    throw new HttpsError("permission-denied", "Friend request not accepted");
  }
  return acceptedTransferIds(accepted);
}

/**
 * Lets the sender try again when the session of a claimed request could not be
 * written. The write may still have landed, so the session goes first: if that
 * fails too, the request stays used rather than opening a second session.
 */
export async function releaseAcceptedRequest(options: {
  db: admin.database.Database;
  recipientUid: string;
  friendRequestId: string;
  sessionId: string;
  sessionRef: admin.database.Reference;
}): Promise<void> {
  const { db, recipientUid, friendRequestId, sessionId, sessionRef } = options;
  try {
    await sessionRef.remove();
    await db
      .ref(`users/${recipientUid}/transfer_requests/${friendRequestId}/sessionId`)
      .transaction((current: unknown) =>
        current === null || current === sessionId ? null : undefined,
      );
  } catch (error) {
    logger.warn("accepted_request_release_failed", {
      friendRequestId,
      error: String(error),
    });
  }
}

function refusalFor(
  request: AcceptedRequest,
  options: ClaimOptions,
  now: number,
): HttpsError | null {
  if (
    request.status !== "accepted" ||
    request.senderId !== options.senderId ||
    request.acceptedDeviceId !== options.recipientDeviceId
  ) {
    return new HttpsError("permission-denied", "Friend request not accepted");
  }
  if (typeof request.expiresAt !== "number" || request.expiresAt <= now) {
    return new HttpsError(
      "failed-precondition",
      "This request has expired. Please send it again.",
    );
  }
  if (request.sessionId) {
    return new HttpsError(
      "failed-precondition",
      "This request was already used. Please send it again.",
    );
  }
  return acceptedTransferIds(request).length === 0
    ? new HttpsError("failed-precondition", "No accepted files")
    : null;
}

function acceptedTransferIds(request: AcceptedRequest): string[] {
  const selected = request.acceptedSenderTransferIds;
  if (Array.isArray(selected)) {
    return selected.filter((id): id is string => typeof id === "string");
  }
  const single = request.senderTransferId;
  return typeof single === "string" ? [single] : [];
}
