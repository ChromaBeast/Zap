import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { assertNotBlockedEitherWay } from "./friend_access";

interface SendFriendRequestRequest {
  targetUid?: string;
  email?: string;
  displayName?: string;
}

export const SendFriendRequest = onCall(
  async (request: CallableRequest<SendFriendRequestRequest>) => {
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
        "You can't send a friend request to yourself."
      );
    }

    await assertNotBlockedEitherWay(
      requesterUid,
      targetUid,
      "You cannot send a friend request to this user."
    );

    const firestore = admin.firestore();
    const [requesterRecord, targetDoc, existingFriend, existingOutgoing, existingIncoming] =
      await Promise.all([
        admin.auth().getUser(requesterUid),
        firestore.collection("users").doc(targetUid).get(),
        firestore
          .collection("users")
          .doc(requesterUid)
          .collection("friends")
          .doc(targetUid)
          .get(),
        firestore
          .collection("users")
          .doc(requesterUid)
          .collection("outgoingRequests")
          .doc(targetUid)
          .get(),
        firestore
          .collection("users")
          .doc(requesterUid)
          .collection("incomingRequests")
          .doc(targetUid)
          .get(),
      ]);

    if (!targetDoc.exists) {
      throw new HttpsError(
        "not-found",
        "This person could not be found."
      );
    }
    if (existingFriend.exists) {
      throw new HttpsError(
        "already-exists",
        "Already friends with this user"
      );
    }
    if (existingOutgoing.exists) {
      throw new HttpsError(
        "already-exists",
        "Friend request already sent"
      );
    }
    if (existingIncoming.exists) {
      throw new HttpsError(
        "failed-precondition",
        "This user already sent you a friend request. Check the Requests tab."
      );
    }

    const targetData = targetDoc.data() ?? {};
    if (targetData.acceptsInvites === false) {
      throw new HttpsError(
        "failed-precondition",
        "This person is not accepting new requests right now."
      );
    }

    const requesterEmail = requesterRecord.email?.trim();
    if (!requesterEmail) {
      throw new HttpsError(
        "failed-precondition",
        "Your account needs an email address before you can send friend requests."
      );
    }

    const targetEmail =
      (typeof targetData.email === "string" && targetData.email.trim()) ||
      data.email?.trim() ||
      "";
    if (!targetEmail) {
      throw new HttpsError(
        "failed-precondition",
        "This person is missing a contact email."
      );
    }

    const requestData = {
      fromUserId: requesterUid,
      fromEmail: requesterEmail,
      fromDisplayName: requesterRecord.displayName?.trim() ?? "",
      toUserId: targetUid,
      toEmail: targetEmail,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    const batch = firestore.batch();
    batch.set(
      firestore
        .collection("users")
        .doc(targetUid)
        .collection("incomingRequests")
        .doc(requesterUid),
      requestData
    );
    batch.set(
      firestore
        .collection("users")
        .doc(requesterUid)
        .collection("outgoingRequests")
        .doc(targetUid),
      requestData
    );
    await batch.commit();

    return {
      targetUid,
      email: targetEmail,
      displayName:
        (typeof targetData.displayName === "string" &&
          targetData.displayName.trim()) ||
        data.displayName?.trim() ||
        "",
    };
  }
);
