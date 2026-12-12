import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import {
  enforceCallableRateLimit,
  FRIEND_REQUEST_PENDING_MAX,
  FRIEND_REQUEST_SEND_WINDOWS,
} from "./callable_rate_limit";
import { assertNotBlockedEitherWay } from "./friend_access";
import {
  PEOPLE_LOOKUP_TOKEN_SECRET,
  verifyPeopleLookupToken,
} from "./people_lookup_token";

interface SendFriendRequestRequest {
  lookupToken?: string;
}

export const SendFriendRequest = onCall(
  { secrets: [PEOPLE_LOOKUP_TOKEN_SECRET] },
  async (request: CallableRequest<SendFriendRequestRequest>) => {
    requireAppCheckWhenEnforced(request);
    const requesterUid = requireVerifiedUser(request);
    const lookupToken = request.data.lookupToken?.trim();
    if (!lookupToken) {
      throw new HttpsError(
        "invalid-argument",
        "Search for this person again before sending a friend request."
      );
    }
    const tokenPayload = verifyPeopleLookupToken({
      token: lookupToken,
      requesterUid,
    });
    const discovery = tokenPayload.discovery ?? "email";
    const targetUid = tokenPayload.targetUid;
    if (targetUid === requesterUid) {
      throw new HttpsError(
        "invalid-argument",
        "You can't send a friend request to yourself."
      );
    }

    await enforceCallableRateLimit({
      uid: requesterUid,
      bucket: "friend_request_send",
      windows: FRIEND_REQUEST_SEND_WINDOWS,
    });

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

    const pendingOutgoing = await firestore
      .collection("users")
      .doc(requesterUid)
      .collection("outgoingRequests")
      .limit(FRIEND_REQUEST_PENDING_MAX)
      .get();
    if (pendingOutgoing.docs.length >= FRIEND_REQUEST_PENDING_MAX) {
      throw new HttpsError(
        "resource-exhausted",
        `You have ${FRIEND_REQUEST_PENDING_MAX} pending friend requests. ` +
          "Cancel some or wait for replies before sending more."
      );
    }

    const targetData = targetDoc.data() ?? {};
    if (
      discovery === "handle" &&
      targetData.handleSearchEnabled === false
    ) {
      throw new HttpsError(
        "permission-denied",
        "This person is no longer discoverable by handle."
      );
    }
    if (
      discovery === "email" &&
      (targetData.visibility === "hidden" ||
        (targetData.visibility === "friends_only" && !existingFriend.exists))
    ) {
      throw new HttpsError(
        "permission-denied",
        "This person is no longer discoverable by email."
      );
    }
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
      (typeof targetData.searchableEmail === "string" &&
        targetData.searchableEmail.trim()) ||
      tokenPayload?.email?.trim() ||
      "";
    if (!targetEmail) {
      throw new HttpsError(
        "failed-precondition",
        "This person is missing a contact email."
      );
    }

    const targetDisplayName =
      (typeof targetData.displayName === "string" &&
        targetData.displayName.trim()) || "";
    const targetIdentifier =
      discovery === "handle"
        ? `@${String(targetData.handleNormalized ?? targetData.handle ?? "")}`
        : targetEmail;
    const requestData = {
      fromUserId: requesterUid,
      fromEmail: requesterEmail,
      fromDisplayName: requesterRecord.displayName?.trim() ?? "",
      toUserId: targetUid,
      toEmail: targetEmail,
      toDisplayName: targetDisplayName,
      toIdentifier: targetIdentifier,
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
      {
        ...requestData,
        // A handle-search result must not reveal an email that the target
        // chose to keep undiscoverable.
        toEmail: discovery === "email" ? targetEmail : "",
      }
    );
    await batch.commit();

    // No uid in the reply: it would turn an email into a stable account id.
    return {
      ...(discovery === "email" ? { email: targetEmail } : {}),
      displayName: targetDisplayName,
    };
  }
);
