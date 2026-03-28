import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { isBlockedEitherWay } from "./friend_access";

interface FindPeopleRequest {
  email?: string;
}

export const FindPeopleByEmail = onCall(
  async (request: CallableRequest<FindPeopleRequest>) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const data = request.data;
    const requesterUid = request.auth.uid;
    const email = data.email?.trim().toLowerCase();
    if (!email || !email.includes("@")) {
      throw new HttpsError(
        "invalid-argument",
        "A valid email is required"
      );
    }

    const firestore = admin.firestore();
    const userQuery = await firestore
      .collection("users")
      .where("searchableEmail", "==", email)
      .limit(1)
      .get();

    if (userQuery.empty) {
      return {
        status: "invite",
        email,
      };
    }

    const targetDoc = userQuery.docs[0];
    const targetUid = targetDoc.id;
    const targetData = targetDoc.data();
    const visibility =
      typeof targetData.visibility === "string"
        ? targetData.visibility
        : "discoverable_by_exact_email";
    const acceptsInvites = targetData.acceptsInvites !== false;

    if (targetUid !== requesterUid) {
      const blocked = await isBlockedEitherWay(requesterUid, targetUid);
      if (blocked || visibility === "hidden") {
        return {
          status: "invite",
          email,
        };
      }
    }

    const [friendDoc, outgoingDoc, incomingDoc] = await Promise.all([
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

    let relationship = "eligible";
    if (targetUid === requesterUid) {
      relationship = "self";
    } else if (friendDoc.exists) {
      relationship = "friend";
    } else if (outgoingDoc.exists) {
      relationship = "outgoing";
    } else if (incomingDoc.exists) {
      relationship = "incoming";
    }

    return {
      status: "found",
      uid: targetUid,
      email: (targetData.email as string | undefined) ?? email,
      displayName: (targetData.displayName as string | undefined) ?? "",
      visibility,
      acceptsInvites,
      relationship,
    };
  }
);
