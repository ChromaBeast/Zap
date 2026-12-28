import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { enforceCallableRateLimit, friendActionWindows } from "./callable_rate_limit";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { assertNotBlockedEitherWay } from "./friend_access";

interface AcceptFriendRequestRequest {
  requesterUid?: string;
}

const BLOCKED_MESSAGE = "You cannot accept a friend request from this user.";

function readTrimmedString(
  source: Record<string, unknown> | undefined,
  key: string
): string {
  const value = source?.[key];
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
      BLOCKED_MESSAGE
    );

    const firestore = admin.firestore();
    const recipientRef = firestore.collection("users").doc(recipientUid);
    const requesterRef = firestore.collection("users").doc(requesterUid);
    const incomingRef = recipientRef.collection("incomingRequests").doc(requesterUid);
    const outgoingRef = requesterRef.collection("outgoingRequests").doc(recipientUid);
    const recipientFriendRef = recipientRef.collection("friends").doc(requesterUid);
    const requesterFriendRef = requesterRef.collection("friends").doc(recipientUid);

    const blockRefs = [
      recipientRef.collection("blockedUsers").doc(requesterUid),
      requesterRef.collection("blockedUsers").doc(recipientUid),
    ];

    const [recipientRecord, requesterRecord] = await Promise.all([
      admin.auth().getUser(recipientUid),
      admin.auth().getUser(requesterUid),
    ]);

    // One transaction for the checks and the writes, so a block or a cancel
    // that lands in between makes this run again and be refused.
    return firestore.runTransaction(async (transaction) => {
      const [
        recipientDoc,
        requesterDoc,
        incomingDoc,
        outgoingDoc,
        recipientFriendDoc,
        requesterFriendDoc,
        ...blockDocs
      ] = await Promise.all(
        [
          recipientRef,
          requesterRef,
          incomingRef,
          outgoingRef,
          recipientFriendRef,
          requesterFriendRef,
          ...blockRefs,
        ].map((ref) => transaction.get(ref))
      );

      if (blockDocs.some((doc) => doc.exists)) {
        throw new HttpsError("permission-denied", BLOCKED_MESSAGE);
      }
      if (!requesterDoc.exists) {
        throw new HttpsError(
          "not-found",
          "This person could not be found."
        );
      }

      if (!incomingDoc.exists || !outgoingDoc.exists) {
        if (recipientFriendDoc.exists && requesterFriendDoc.exists) {
          transaction.delete(incomingRef);
          transaction.delete(outgoingRef);
          return { requesterUid, alreadyFriends: true };
        }

        throw new HttpsError(
          "failed-precondition",
          "This friend request is no longer available."
        );
      }

      const requester = requesterContact(
        requesterRecord,
        requesterDoc.data(),
        incomingDoc.data(),
        outgoingDoc.data()
      );
      const recipient = recipientContact(
        recipientRecord,
        recipientDoc.data(),
        incomingDoc.data(),
        outgoingDoc.data()
      );

      transaction.delete(incomingRef);
      transaction.delete(outgoingRef);
      transaction.set(recipientFriendRef, {
        userId: requesterUid,
        ...requester,
        isFavorite: false,
        addedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      transaction.set(requesterFriendRef, {
        userId: recipientUid,
        ...recipient,
        isFavorite: false,
        addedAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return { requesterUid, ...requester };
    });
  }
);

type DocData = Record<string, unknown> | undefined;

interface FriendContact {
  email: string;
  displayName: string;
}

function requesterContact(
  record: admin.auth.UserRecord,
  profile: DocData,
  incoming: DocData,
  outgoing: DocData
): FriendContact {
  // Only the Auth record is trusted: the profile doc and request edges were
  // client-writable, so a requester could have planted another address there.
  const email = record.email?.trim();
  if (!email) {
    throw new HttpsError(
      "failed-precondition",
      "This person is missing a contact email."
    );
  }
  return {
    email,
    displayName:
      readTrimmedString(profile, "displayName") ||
      readTrimmedString(incoming, "fromDisplayName") ||
      readTrimmedString(outgoing, "fromDisplayName"),
  };
}

function recipientContact(
  record: admin.auth.UserRecord,
  profile: DocData,
  incoming: DocData,
  outgoing: DocData
): FriendContact {
  const email =
    record.email?.trim() ||
    readTrimmedString(profile, "email") ||
    readTrimmedString(incoming, "toEmail") ||
    readTrimmedString(outgoing, "toEmail");
  if (!email) {
    throw new HttpsError(
      "failed-precondition",
      "Your account needs an email address before you can accept friend requests."
    );
  }
  return {
    email,
    displayName:
      readTrimmedString(profile, "displayName") ||
      record.displayName?.trim() ||
      "",
  };
}
