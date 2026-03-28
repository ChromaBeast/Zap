import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

interface RemoveFriendRequest {
  friendUid?: string;
}

export const RemoveFriend = onCall(
  async (request: CallableRequest<RemoveFriendRequest>) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const data = request.data;
    const requesterUid = request.auth.uid;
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

    return {
      requesterRemoved: requesterDocs.size,
      friendRemoved: friendDocs.size,
    };
  }
);
