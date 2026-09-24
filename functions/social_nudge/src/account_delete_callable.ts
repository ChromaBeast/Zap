import * as admin from "firebase-admin";
import { onCall } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";

export const account_delete_v1 = onCall(async (request) => {
  requireAppCheckWhenEnforced(request);
  const uid = requireVerifiedUser(request);

  const firestore = admin.firestore();
  const userRef = firestore.collection("users").doc(uid);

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

  // Best-effort cleanup for known user-owned collections.
  const subcollections = [
    "friends",
    "incomingRequests",
    "outgoingRequests",
    "blockedUsers",
    "inviteRecords",
  ];

  for (const name of subcollections) {
    const snap = await userRef.collection(name).limit(500).get();
    if (snap.empty) continue;
    const batch = firestore.batch();
    for (const doc of snap.docs) {
      batch.delete(doc.ref);
    }
    await batch.commit();
  }

  await Promise.all([
    userRef.collection("public").doc("profile").delete().catch(() => undefined),
    userRef.delete().catch(() => undefined),
    admin.database().ref(`users/${uid}`).remove().catch(() => undefined),
    admin.database().ref(`transferRequests/${uid}`).remove().catch(() => undefined),
    admin.auth().deleteUser(uid).catch(() => undefined),
  ]);

  return { ok: true };
});
