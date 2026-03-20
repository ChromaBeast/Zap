import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";
import { assertFriendsOrSelf } from "./friend_access";

interface TransferSessionRequest {
  recipientUid: string;
  recipientDeviceId?: string;
  senderDeviceId?: string;
  transferId?: string;
}

const SESSION_TTL_MS = 15 * 60 * 1000;

export const CreateTransferSession = functions.https.onCall(
  async (data: TransferSessionRequest, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const senderId = context.auth.uid;
    const { recipientUid, recipientDeviceId, senderDeviceId, transferId } = data;
    if (!recipientUid) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing required field: recipientUid"
      );
    }

    await assertFriendsOrSelf(senderId, recipientUid);

    const db = admin.database();
    const senderRef = db.ref(`transfer_sessions/${senderId}`);
    const transferRef = transferId ? senderRef.child(transferId) : senderRef.push();
    const sessionId = transferId ?? transferRef.key;
    if (!sessionId) {
      throw new functions.https.HttpsError(
        "internal",
        "Failed to create transfer session"
      );
    }

    const expiresAt = Date.now() + SESSION_TTL_MS;
    await transferRef.set({
      recipientUid,
      recipientDeviceId: recipientDeviceId ?? null,
      senderDeviceId: senderDeviceId ?? null,
      createdAt: admin.database.ServerValue.TIMESTAMP,
      expiresAt,
      status: "pending",
    });

    return { transferId: sessionId, expiresAt };
  }
);
