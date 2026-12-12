import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { enforceCallableRateLimit, friendActionWindows } from "./callable_rate_limit";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { endTransferSessionsBetween } from "./transfer_session_cleanup";

interface BlockUserRequest {
  targetUid?: string;
  email?: string;
  displayName?: string;
}

export const BlockUser = onCall(
  async (request: CallableRequest<BlockUserRequest>) => {
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const requesterUid = requireVerifiedUser(request);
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

    await enforceCallableRateLimit({
      uid: requesterUid,
      bucket: "block_user",
      windows: friendActionWindows("block"),
    });

    const firestore = admin.firestore();
    // The block record is readable by the blocker, so it only holds what they
    // already had: their friend or request record, or what they passed in.
    // Never the target's private email, which may be hidden from them.
    const requesterRef = firestore.collection("users").doc(requesterUid);
    const [friendEdge, incoming, outgoing] = await Promise.all([
      requesterRef.collection("friends").doc(targetUid).get(),
      requesterRef.collection("incomingRequests").doc(targetUid).get(),
      requesterRef.collection("outgoingRequests").doc(targetUid).get(),
    ]);
    const known = (
      snapshot: FirebaseFirestore.DocumentSnapshot,
      field: string
    ): string => {
      const value = (snapshot.data() as Record<string, unknown> | undefined)?.[
        field
      ];
      return typeof value === "string" ? value.trim() : "";
    };
    const email =
      known(friendEdge, "email") ||
      known(incoming, "fromEmail") ||
      known(outgoing, "toEmail") ||
      data.email?.trim() ||
      "";
    const displayName =
      known(friendEdge, "displayName") ||
      known(incoming, "fromDisplayName") ||
      known(outgoing, "toDisplayName") ||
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
        // Lets account deletion find blocks other people hold about an account.
        blockedUid: targetUid,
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
    // Open sessions would otherwise keep their signaling access.
    await endTransferSessionsBetween(requesterUid, targetUid);

    return {
      blockedUid: targetUid,
    };
  }
);
