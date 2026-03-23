import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";

export async function areMutualFriends(
  senderId: string,
  recipientUid: string
): Promise<boolean> {
  const firestore = admin.firestore();
  const [senderView, recipientView] = await Promise.all([
    firestore
      .collection("users")
      .doc(senderId)
      .collection("friends")
      .doc(recipientUid)
      .get(),
    firestore
      .collection("users")
      .doc(recipientUid)
      .collection("friends")
      .doc(senderId)
      .get(),
  ]);

  return senderView.exists && recipientView.exists;
}

export async function assertFriendsOrSelf(
  senderId: string,
  recipientUid: string,
  errorMessage = "You can only send file requests to friends"
): Promise<void> {
  if (senderId === recipientUid) return;

  const isMutualFriend = await areMutualFriends(senderId, recipientUid);
  if (!isMutualFriend) {
    functions.logger.warn(
      `Blocked: ${senderId} and ${recipientUid} are not mutually trusted friends`
    );
    throw new functions.https.HttpsError("permission-denied", errorMessage);
  }
}

export async function assertMutualFriends(
  senderId: string,
  recipientUid: string,
  errorMessage = "You can only send file requests to friends"
): Promise<void> {
  const isMutualFriend = await areMutualFriends(senderId, recipientUid);
  if (!isMutualFriend) {
    functions.logger.warn(
      `Blocked: ${senderId} and ${recipientUid} are not mutually trusted friends`
    );
    throw new functions.https.HttpsError("permission-denied", errorMessage);
  }
}
