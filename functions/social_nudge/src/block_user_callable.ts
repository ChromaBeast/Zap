import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

interface BlockUserRequest {
  targetUid?: string;
  email?: string;
  displayName?: string;
}

export const BlockUser = onCall(
  async (request: CallableRequest<BlockUserRequest>) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const data = request.data;
    const requesterUid = request.auth.uid;
    const targetUid = data.targetUid?.trim();
    if (!targetUid) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required field: targetUid"
      );
    }
    if (targetUid === requesterUid) {
      throw new HttpsError(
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
