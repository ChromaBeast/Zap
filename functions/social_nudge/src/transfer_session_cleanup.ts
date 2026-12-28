import * as admin from "firebase-admin";

/** No session, however often kept alive, outlives this. */
export const MAX_SESSION_LIFETIME_MS = 24 * 60 * 60 * 1000;

/**
 * Removes every transfer session either user opened to the other, so a block
 * or unfriend also ends the signaling access those sessions grant.
 */
export async function endTransferSessionsBetween(
  a: string,
  b: string
): Promise<number> {
  const db = admin.database();
  let removed = 0;
  for (const [senderUid, recipientUid] of [
    [a, b],
    [b, a],
  ]) {
    const snapshot = await db
      .ref(`transfer_sessions/${senderUid}`)
      .orderByChild("recipientUid")
      .equalTo(recipientUid)
      .get();
    const sessions = (snapshot.val() ?? {}) as Record<string, unknown>;
    for (const transferId of Object.keys(sessions)) {
      await db.ref(`transfer_sessions/${senderUid}/${transferId}`).remove();
      removed += 1;
    }
  }
  return removed;
}

/**
 * Unanswered transfer requests. The sender's app gives up after a minute, so
 * a day only covers a recipient who opens the app much later.
 */
export const PENDING_REQUEST_TTL_MS = 24 * 60 * 60 * 1000;
