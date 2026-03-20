import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";

export async function assertFriendsOrSelf(
  senderId: string,
  recipientUid: string
): Promise<void> {
  if (senderId === recipientUid) return;

  const firestore = admin.firestore();
  const friendDoc = await firestore
    .collection("users")
    .doc(senderId)
    .collection("friends")
    .doc(recipientUid)
    .get();

  if (!friendDoc.exists) {
    functions.logger.warn(
      `Blocked: ${senderId} is not friends with ${recipientUid}`
    );
    throw new functions.https.HttpsError(
      "permission-denied",
      "You can only send file requests to friends"
    );
  }
}
