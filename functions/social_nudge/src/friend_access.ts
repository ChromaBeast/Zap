import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";

export async function isBlockedEitherWay(
  senderId: string,
  recipientUid: string
): Promise<boolean> {
  const firestore = admin.firestore();
  const [senderBlockedRecipient, recipientBlockedSender] = await Promise.all([
    firestore
      .collection("users")
      .doc(senderId)
      .collection("blockedUsers")
      .doc(recipientUid)
      .get(),
    firestore
      .collection("users")
      .doc(recipientUid)
      .collection("blockedUsers")
      .doc(senderId)
      .get(),
  ]);

  return senderBlockedRecipient.exists || recipientBlockedSender.exists;
}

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

export async function assertNotBlockedEitherWay(
  senderId: string,
  recipientUid: string,
  errorMessage = "You cannot contact this user"
): Promise<void> {
  if (senderId === recipientUid) return;

  const blocked = await isBlockedEitherWay(senderId, recipientUid);
  if (blocked) {
    functions.logger.warn(
      `Blocked contact attempt between ${senderId} and ${recipientUid}`
    );
    throw new functions.https.HttpsError("permission-denied", errorMessage);
  }
}

export async function assertFriendsOrSelf(
  senderId: string,
  recipientUid: string,
  errorMessage = "You can only send file requests to friends"
): Promise<void> {
  if (senderId === recipientUid) return;

  await assertNotBlockedEitherWay(senderId, recipientUid);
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
  await assertNotBlockedEitherWay(senderId, recipientUid);
  const isMutualFriend = await areMutualFriends(senderId, recipientUid);
  if (!isMutualFriend) {
    functions.logger.warn(
      `Blocked: ${senderId} and ${recipientUid} are not mutually trusted friends`
    );
    throw new functions.https.HttpsError("permission-denied", errorMessage);
  }
}
