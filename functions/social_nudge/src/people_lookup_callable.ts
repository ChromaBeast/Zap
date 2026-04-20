import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { isBlockedEitherWay } from "./friend_access";
import { enforcePeopleLookupRateLimit } from "./people_lookup_rate_limit";
import {
  createPeopleLookupToken,
  PEOPLE_LOOKUP_TOKEN_SECRET,
} from "./people_lookup_token";

interface FindPeopleRequest {
  email?: string;
}

export const FindPeopleByEmail = onCall(
  { secrets: [PEOPLE_LOOKUP_TOKEN_SECRET] },
  async (request: CallableRequest<FindPeopleRequest>) => {
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const requesterUid = requireVerifiedUser(request);
    const email = data.email?.trim().toLowerCase();
    if (!email || !email.includes("@")) {
      throw new HttpsError(
        "invalid-argument",
        "A valid email is required"
      );
    }
    const appId = request.app?.appId?.trim() ?? "unknown";
    await enforcePeopleLookupRateLimit({
      requesterUid,
      appId,
      email,
    });

    const firestore = admin.firestore();
    const userQuery = await firestore
      .collection("users")
      .where("searchableEmail", "==", email)
      .limit(1)
      .get();

    if (userQuery.empty) {
      return {
        status: "invite",
        canInvite: true,
        canRequest: false,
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
          canInvite: true,
          canRequest: false,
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

    const canRequest =
      relationship === "eligible" && acceptsInvites && targetUid !== requesterUid;
    const lookupToken = createPeopleLookupToken({
      requesterUid,
      targetUid,
      email,
    });
    const response: Record<string, unknown> = {
      status: "found",
      canInvite: true,
      canRequest,
      relationship,
      lookupToken,
      email,
    };
    if (targetUid === requesterUid) {
      response.uid = targetUid;
      response.displayName = (targetData.displayName as string | undefined) ?? "";
      response.acceptsInvites = acceptsInvites;
      response.visibility = visibility;
    }
    return response;
  }
);
