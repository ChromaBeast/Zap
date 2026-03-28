import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import {
  enforceNearbyDeviceRateLimit,
  writeNearbyAudit,
} from "./nearby_limits";
import { resolveTransferAuthorization } from "./transfer_access";

interface TransferSessionRequest {
  recipientUid: string;
  recipientDeviceId?: string;
  senderDeviceId?: string;
  transferId?: string;
}

const SESSION_TTL_MS = 2 * 60 * 60 * 1000;
const NEARBY_SESSION_WINDOW_MS = 60 * 1000;
const MAX_NEARBY_SESSIONS_PER_MINUTE = 6;

export const CreateTransferSession = onCall(
  async (request: CallableRequest<TransferSessionRequest>) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const data = request.data;
    const senderId = request.auth.uid;
    const { recipientUid, recipientDeviceId, senderDeviceId, transferId } = data;
    if (!recipientUid || !recipientDeviceId || !senderDeviceId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields: recipientUid, recipientDeviceId, senderDeviceId"
      );
    }

    const db = admin.database();
    const authorization = await resolveTransferAuthorization({
      senderId,
      recipientUid,
      recipientDeviceId,
      senderDeviceId,
      requireRecipientDevice: true,
    });
    if (authorization.authorizationMode === "nearby") {
      await enforceNearbyDeviceRateLimit({
        db,
        kind: "session",
        senderUid: senderId,
        recipientUid,
        recipientDeviceId,
        maxEvents: MAX_NEARBY_SESSIONS_PER_MINUTE,
        windowMs: NEARBY_SESSION_WINDOW_MS,
        errorMessage: "Too many nearby transfer attempts. Please wait and try again.",
      });
    }

    const senderRef = db.ref(`transfer_sessions/${senderId}`);
    const transferRef = transferId ? senderRef.child(transferId) : senderRef.push();
    const sessionId = transferId ?? transferRef.key;
    if (!sessionId) {
      throw new HttpsError(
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
      authorizationMode: authorization.authorizationMode,
      networkHintHash: authorization.networkHintHash ?? null,
    });

    if (authorization.authorizationMode === "nearby") {
      await writeNearbyAudit({
        db,
        event: "session_created",
        senderUid: senderId,
        senderDeviceId,
        recipientUid,
        recipientDeviceId,
        authorizationMode: authorization.authorizationMode,
        networkHintHash: authorization.networkHintHash,
        transferId: sessionId,
      });
    }

    return {
      transferId: sessionId,
      expiresAt,
      authorizationMode: authorization.authorizationMode,
      networkHintHash: authorization.networkHintHash ?? null,
    };
  }
);
