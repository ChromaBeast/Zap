import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { enforceCallableRateLimit, friendActionWindows } from "./callable_rate_limit";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { endTransferSessionsBetween } from "./transfer_session_cleanup";

interface RemoveFriendRequest {
  friendUid?: string;
}

export const RemoveFriend = onCall(
  async (request: CallableRequest<RemoveFriendRequest>) => {
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const requesterUid = requireVerifiedUser(request);
    const friendUid = data.friendUid?.trim();
    if (!friendUid) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required field: friendUid"
      );
    }

    if (friendUid === requesterUid) {
      throw new HttpsError(
        "invalid-argument",
        "Cannot remove yourself as a friend"
      );
    }

    await enforceCallableRateLimit({
      uid: requesterUid,
      bucket: "friend_remove",
      windows: friendActionWindows("friend removal"),
    });

    const firestore = admin.firestore();
    const requesterFriendsRef = firestore
      .collection("users")
      .doc(requesterUid)
      .collection("friends");
    const friendFriendsRef = firestore
      .collection("users")
      .doc(friendUid)
      .collection("friends");

    const [requesterDocs, friendDocs] = await Promise.all([
      requesterFriendsRef.where("userId", "==", friendUid).get(),
      friendFriendsRef.where("userId", "==", requesterUid).get(),
    ]);

    const batch = firestore.batch();
    requesterDocs.docs.forEach((doc) => batch.delete(doc.ref));
    friendDocs.docs.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();

    const db = admin.database();
    await Promise.all([
      db.ref(`users/${requesterUid}/friends/${friendUid}`).remove(),
      db.ref(`users/${friendUid}/friends/${requesterUid}`).remove(),
    ]);
    // Open sessions would otherwise keep their signaling access.
    await endTransferSessionsBetween(requesterUid, friendUid);

    return {
      requesterRemoved: requesterDocs.size,
      friendRemoved: friendDocs.size,
    };
  }
);
