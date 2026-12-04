import * as admin from "firebase-admin";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced } from "./auth_guard";

/**
 * Edges kept under another user's doc that point back at this account:
 * [this user's subcollection, the other user's mirror subcollection].
 */
const MIRRORED_EDGES: ReadonlyArray<readonly [string, string]> = [
  ["friends", "friends"],
  ["incomingRequests", "outgoingRequests"],
  ["outgoingRequests", "incomingRequests"],
];

/** Realtime Database nodes keyed by the account's uid. */
const RTDB_ROOTS = [
  "users",
  "presence",
  "signaling",
  "transfers",
  "transfer_sessions",
  "transfer_request_audit",
  "transfer_request_rate",
  "nearby_audit",
  "turn_credentials_rate",
];

const BATCH_LIMIT = 400;

export const account_delete_v1 = onCall(async (request) => {
  requireAppCheckWhenEnforced(request);
  // Every signed-in account can delete itself, verified email or not.
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated");
  }
  const uid = request.auth.uid;
  const firestore = admin.firestore();
  const userRef = firestore.collection("users").doc(uid);

  try {
    await releaseHandle(firestore, userRef, uid);
    await deleteMirroredEdges(firestore, userRef, uid);
    // Removes the user doc and everything under it, however many docs.
    await firestore.recursiveDelete(userRef);
    const database = admin.database();
    await Promise.all(
      RTDB_ROOTS.map((root) => database.ref(`${root}/${uid}`).remove())
    );
    await deleteAuthUser(uid);
  } catch (error) {
    console.error("account_delete_failed", { uid, error: String(error) });
    throw new HttpsError(
      "internal",
      "Your account could not be fully deleted. Please try again."
    );
  }

  return { ok: true };
});

async function releaseHandle(
  firestore: admin.firestore.Firestore,
  userRef: admin.firestore.DocumentReference,
  uid: string
): Promise<void> {
  await firestore.runTransaction(async (transaction) => {
    const userSnapshot = await transaction.get(userRef);
    const normalizedHandle = userSnapshot.data()?.handleNormalized;
    if (typeof normalizedHandle !== "string" || !normalizedHandle) return;
    const handleRef = firestore.collection("handles").doc(normalizedHandle);
    const handleSnapshot = await transaction.get(handleRef);
    if (handleSnapshot.exists && handleSnapshot.data()?.uid === uid) {
      transaction.delete(handleRef);
    }
  });
}

/** Deletes the other side of every friend and request edge. */
async function deleteMirroredEdges(
  firestore: admin.firestore.Firestore,
  userRef: admin.firestore.DocumentReference,
  uid: string
): Promise<void> {
  const refs: admin.firestore.DocumentReference[] = [];
  for (const [own, theirs] of MIRRORED_EDGES) {
    const snapshot = await userRef.collection(own).get();
    for (const doc of snapshot.docs) {
      refs.push(
        firestore.collection("users").doc(doc.id).collection(theirs).doc(uid)
      );
    }
  }
  for (let start = 0; start < refs.length; start += BATCH_LIMIT) {
    const batch = firestore.batch();
    for (const ref of refs.slice(start, start + BATCH_LIMIT)) {
      batch.delete(ref);
    }
    await batch.commit();
  }
}

async function deleteAuthUser(uid: string): Promise<void> {
  try {
    await admin.auth().deleteUser(uid);
  } catch (error) {
    // A retry after the user was already removed has nothing left to do.
    if ((error as { code?: string }).code === "auth/user-not-found") return;
    throw error;
  }
}
