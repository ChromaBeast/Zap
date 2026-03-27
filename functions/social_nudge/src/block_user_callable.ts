import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";

interface BlockUserRequest {
  targetUid?: string;
  email?: string;
  displayName?: string;
}

export const BlockUser = functions.https.onCall(
  async (data: BlockUserRequest, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const requesterUid = context.auth.uid;
    const targetUid = data.targetUid?.trim();
    if (!targetUid) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing required field: targetUid"
      );
    }
    if (targetUid === requesterUid) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Cannot block yourself"
      );
    }

    const firestore = admin.firestore();
    const targetProfile = await firestore.collection("users").doc(targetUid).get();
    const targetData = targetProfile.data() ?? {};
    const email =
      (typeof targetData.email === "string" && targetData.email.trim()) ||
      data.email?.trim() ||
      "";
    const displayName =
      (typeof targetData.displayName === "string" &&
        targetData.displayName.trim()) ||
      data.displayName?.trim() ||
      "";

    const batch = firestore.batch();
    batch.set(
      firestore
        .collection("users")
        .doc(requesterUid)
        .collection("blockedUsers")
        .doc(targetUid),
      {
        email,
        displayName,
        blockedAt: admin.firestore.FieldValue.serverTimestamp(),
      },
      { merge: true }
    );

    batch.delete(
      firestore.collection("users").doc(requesterUid).collection("friends").doc(targetUid)
    );
    batch.delete(
      firestore.collection("users").doc(targetUid).collection("friends").doc(requesterUid)
    );
    batch.delete(
      firestore
        .collection("users")
        .doc(requesterUid)
        .collection("incomingRequests")
        .doc(targetUid)
    );
    batch.delete(
      firestore
        .collection("users")
        .doc(requesterUid)
        .collection("outgoingRequests")
        .doc(targetUid)
    );
    batch.delete(
      firestore
        .collection("users")
        .doc(targetUid)
        .collection("incomingRequests")
        .doc(requesterUid)
    );
    batch.delete(
      firestore
        .collection("users")
        .doc(targetUid)
        .collection("outgoingRequests")
        .doc(requesterUid)
    );
    await batch.commit();

    const db = admin.database();
    await Promise.all([
      db.ref(`users/${requesterUid}/friends/${targetUid}`).remove(),
      db.ref(`users/${targetUid}/friends/${requesterUid}`).remove(),
    ]);

    return {
      blockedUid: targetUid,
    };
  }
);
