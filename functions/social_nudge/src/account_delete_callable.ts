import * as admin from "firebase-admin";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { alphaSignupDocId, normalizeAlphaEmail } from "./alpha_signup_logic";
import { requireAppCheckWhenEnforced } from "./auth_guard";
import {
  ACCOUNT_DELETE_WINDOWS,
  enforceCallableRateLimit,
} from "./callable_rate_limit";

/**
 * Edges kept under another user's doc that point back at this account:
 * [this user's subcollection, the other user's mirror subcollection].
 */
const MIRRORED_EDGES: ReadonlyArray<readonly [string, string]> = [
  ["friends", "friends"],
  ["incomingRequests", "outgoingRequests"],
  ["outgoingRequests", "incomingRequests"],
];

/**
 * Realtime Database nodes keyed by the account's uid. The rate counters are
 * left out: the caller's ID token outlives the account by up to an hour, so
 * clearing them would reset every limit. They hold only a time and a count,
 * and the sweeper removes them about a day later.
 */
const RTDB_ROOTS = [
  "users",
  "presence",
  "signaling",
  "transfers",
  "transfer_sessions",
  "transfer_request_audit",
  "nearby_audit",
];

const BATCH_LIMIT = 400;
/** The app asks for the password right before it calls. */
export const RECENT_SIGN_IN_MS = 10 * 60 * 1000;

export const account_delete_v1 = onCall(async (request) => {
  requireAppCheckWhenEnforced(request);
  // Every signed-in account can delete itself, verified email or not.
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "User must be authenticated");
  }
  const uid = request.auth.uid;
  requireRecentSignIn(request.auth.token?.auth_time);
  await enforceCallableRateLimit({
    uid,
    bucket: "account_delete",
    windows: ACCOUNT_DELETE_WINDOWS,
  });
  const firestore = admin.firestore();
  const userRef = firestore.collection("users").doc(uid);

  try {
    // Read before anything is deleted: the email is gone with the Auth user
    // and the friend ids are gone with the Firestore and RTDB records. Every
    // step below is idempotent, and the Auth user goes last, so a failed run
    // can simply be retried while those inputs still exist.
    const email = await readAuthEmail(uid);
    const database = admin.database();
    const friendIds = await collectFriendIds(userRef, database, uid);

    await releaseHandle(firestore, userRef, uid);
    await deleteOtherUsersRealtimeData(database, uid, friendIds);
    await deleteMirroredEdges(firestore, userRef, uid);
    await deleteBlocksHeldByOthers(firestore, uid);
    // Removes the user doc and everything under it, however many docs.
    await firestore.recursiveDelete(userRef);
    await Promise.all(
      RTDB_ROOTS.map((root) => database.ref(`${root}/${uid}`).remove())
    );
    await deleteAlphaTester(firestore, email);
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

/** A stolen or borrowed session alone must not be enough to delete. */
function requireRecentSignIn(authTimeSeconds: number | undefined): void {
  const signedInAt = (authTimeSeconds ?? 0) * 1000;
  if (Date.now() - signedInAt <= RECENT_SIGN_IN_MS) return;
  throw new HttpsError(
    "failed-precondition",
    "Please confirm your password again to delete your account."
  );
}

/** Null unless verified: the signup entry it selects may be someone else's. */
async function readAuthEmail(uid: string): Promise<string | null> {
  try {
    const record = await admin.auth().getUser(uid);
    return record?.emailVerified ? normalizeAlphaEmail(record.email) : null;
  } catch (error) {
    // Already deleted on an earlier attempt; nothing to look up.
    if ((error as { code?: string }).code === "auth/user-not-found") return null;
    throw error;
  }
}

/** Friends from Firestore plus the client-written RTDB mirror. */
async function collectFriendIds(
  userRef: admin.firestore.DocumentReference,
  database: admin.database.Database,
  uid: string
): Promise<string[]> {
  const ids = new Set<string>();
  const friends = await userRef.collection("friends").get();
  friends.docs.forEach((doc) => ids.add(doc.id));
  const mirror = await database.ref(`users/${uid}/friends`).get();
  const value = mirror.val();
  if (value && typeof value === "object") {
    Object.keys(value).forEach((id) => ids.add(id));
  }
  ids.delete(uid);
  return [...ids];
}

/**
 * Removes this uid from RTDB records that live under other users: their
 * friend mirror, and transfer records they sent to this account.
 * Transfers are only searched under friends (a recipient query needs a sender
 * path); records from non-friends age out through the transfer sweeper.
 */
async function deleteOtherUsersRealtimeData(
  database: admin.database.Database,
  uid: string,
  friendIds: readonly string[]
): Promise<void> {
  await Promise.all(
    friendIds.map(async (friendId) => {
      await database.ref(`users/${friendId}/friends/${uid}`).remove();
      const sent = await database
        .ref(`transfers/${friendId}`)
        .orderByChild("recipientUid")
        .equalTo(uid)
        .get();
      const records = sent.val();
      if (!records || typeof records !== "object") return;
      await Promise.all(
        Object.keys(records).map((transferId) =>
          database.ref(`transfers/${friendId}/${transferId}`).remove()
        )
      );
    })
  );
}

/**
 * Block records other users hold about this account carry its email and
 * name. They are found through the `blockedUid` field that BlockUser writes
 * (collection-group index declared in firestore.indexes.json). Records
 * written before that field existed cannot be found and are not removed.
 */
async function deleteBlocksHeldByOthers(
  firestore: admin.firestore.Firestore,
  uid: string
): Promise<void> {
  let refs: admin.firestore.DocumentReference[];
  try {
    const held = await firestore
      .collectionGroup("blockedUsers")
      .where("blockedUid", "==", uid)
      .get();
    refs = held.docs.map((doc) => doc.ref);
  } catch (error) {
    // Most likely the collection-group index is not deployed yet. Deleting
    // the account matters more than this cleanup, so log and continue.
    console.error("account_delete_blocks_scan_failed", {
      uid,
      error: String(error),
    });
    return;
  }
  await commitDeletes(firestore, refs);
}

async function deleteAlphaTester(
  firestore: admin.firestore.Firestore,
  email: string | null
): Promise<void> {
  if (!email) return;
  await firestore.collection("alpha_testers").doc(alphaSignupDocId(email)).delete();
}

async function commitDeletes(
  firestore: admin.firestore.Firestore,
  refs: admin.firestore.DocumentReference[]
): Promise<void> {
  for (let start = 0; start < refs.length; start += BATCH_LIMIT) {
    const batch = firestore.batch();
    for (const ref of refs.slice(start, start + BATCH_LIMIT)) {
      batch.delete(ref);
    }
    await batch.commit();
  }
}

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
  await commitDeletes(firestore, refs);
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
