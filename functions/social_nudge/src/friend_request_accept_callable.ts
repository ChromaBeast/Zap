import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { enforceCallableRateLimit, friendActionWindows } from "./callable_rate_limit";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { assertNotBlockedEitherWay } from "./friend_access";

interface AcceptFriendRequestRequest {
  requesterUid?: string;
}

function readTrimmedString(source: Record<string, unknown>, key: string): string {
  const value = source[key];
  return typeof value === "string" ? value.trim() : "";
}

export const AcceptFriendRequest = onCall(
  async (request: CallableRequest<AcceptFriendRequestRequest>) => {
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const recipientUid = requireVerifiedUser(request);
    const requesterUid = data.requesterUid?.trim();
    if (!requesterUid) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required field: requesterUid"
      );
    }
    if (requesterUid === recipientUid) {
      throw new HttpsError(
        "invalid-argument",
        "You cannot accept your own friend request."
      );
    }

    await enforceCallableRateLimit({
      uid: recipientUid,
      bucket: "friend_request_accept",
      windows: friendActionWindows("friend request"),
    });

    await assertNotBlockedEitherWay(
      recipientUid,
      requesterUid,
      "You cannot accept a friend request from this user."
    );

    const firestore = admin.firestore();
    const recipientRef = firestore.collection("users").doc(recipientUid);
    const requesterRef = firestore.collection("users").doc(requesterUid);
    const incomingRef = recipientRef.collection("incomingRequests").doc(requesterUid);
    const outgoingRef = requesterRef.collection("outgoingRequests").doc(recipientUid);
    const recipientFriendRef = recipientRef.collection("friends").doc(requesterUid);
    const requesterFriendRef = requesterRef.collection("friends").doc(recipientUid);

    const [
      recipientRecord,
      requesterRecord,
      recipientDoc,
      requesterDoc,
      incomingDoc,
      outgoingDoc,
      recipientFriendDoc,
      requesterFriendDoc,
    ] = await Promise.all([
      admin.auth().getUser(recipientUid),
      admin.auth().getUser(requesterUid),
      recipientRef.get(),
      requesterRef.get(),
      incomingRef.get(),
      outgoingRef.get(),
      recipientFriendRef.get(),
      requesterFriendRef.get(),
    ]);

    if (!requesterDoc.exists) {
      throw new HttpsError(
        "not-found",
        "This person could not be found."
      );
    }

    const incomingData = (incomingDoc.data() ?? {}) as Record<string, unknown>;
    const outgoingData = (outgoingDoc.data() ?? {}) as Record<string, unknown>;

    if (!incomingDoc.exists || !outgoingDoc.exists) {
      if (recipientFriendDoc.exists && requesterFriendDoc.exists) {
        const cleanupBatch = firestore.batch();
        cleanupBatch.delete(incomingRef);
        cleanupBatch.delete(outgoingRef);
        await cleanupBatch.commit();

        return {
          requesterUid,
          alreadyFriends: true,
        };
      }

      throw new HttpsError(
        "failed-precondition",
        "This friend request is no longer available."
      );
    }

    const requesterData = (requesterDoc.data() ?? {}) as Record<string, unknown>;
    const recipientData = (recipientDoc.data() ?? {}) as Record<string, unknown>;

    // Only the Auth record is trusted: the profile doc and request edges were
    // client-writable, so a requester could have planted another address there.
    const requesterEmail = requesterRecord.email?.trim();
    if (!requesterEmail) {
      throw new HttpsError(
        "failed-precondition",
        "This person is missing a contact email."
      );
    }

    const recipientEmail =
      recipientRecord.email?.trim() ||
      readTrimmedString(recipientData, "email") ||
      readTrimmedString(incomingData, "toEmail") ||
      readTrimmedString(outgoingData, "toEmail");
    if (!recipientEmail) {
      throw new HttpsError(
        "failed-precondition",
        "Your account needs an email address before you can accept friend requests."
      );
    }

    const requesterDisplayName =
      readTrimmedString(requesterData, "displayName") ||
      readTrimmedString(incomingData, "fromDisplayName") ||
      readTrimmedString(outgoingData, "fromDisplayName");
    const recipientDisplayName =
      readTrimmedString(recipientData, "displayName") ||
      recipientRecord.displayName?.trim() ||
      "";

    const batch = firestore.batch();
    batch.delete(incomingRef);
    batch.delete(outgoingRef);
    batch.set(recipientFriendRef, {
      userId: requesterUid,
      email: requesterEmail,
      displayName: requesterDisplayName,
      isFavorite: false,
      addedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    batch.set(requesterFriendRef, {
      userId: recipientUid,
      email: recipientEmail,
      displayName: recipientDisplayName,
      isFavorite: false,
      addedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    await batch.commit();

    return {
      requesterUid,
      email: requesterEmail,
      displayName: requesterDisplayName,
    };
  }
);
