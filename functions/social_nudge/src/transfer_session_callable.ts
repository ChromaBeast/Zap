import * as admin from "firebase-admin";
import {
  onCall,
  HttpsError,
  type CallableRequest,
} from "firebase-functions/v2/https";
import { requireVerifiedUser } from "./auth_guard";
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

interface KeepTransferSessionAliveRequest {
  transferId: string;
}

const SESSION_TTL_MS = 2 * 60 * 60 * 1000;
const SESSION_EXTENSION_THRESHOLD_MS = 30 * 60 * 1000;
const NEARBY_SESSION_WINDOW_MS = 60 * 1000;
const MAX_NEARBY_SESSIONS_PER_MINUTE = 6;

export const CreateTransferSession = onCall(
  async (request: CallableRequest<TransferSessionRequest>) => {
    const data = request.data;
    const senderId = requireVerifiedUser(request);
    const { recipientUid, recipientDeviceId, senderDeviceId, transferId } =
      data;
    if (!recipientUid || !recipientDeviceId || !senderDeviceId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields: recipientUid, recipientDeviceId, senderDeviceId",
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
        errorMessage:
          "Too many nearby transfer attempts. Please wait and try again.",
      });
    }

    const senderRef = db.ref(`transfer_sessions/${senderId}`);
    const transferRef = transferId
      ? senderRef.child(transferId)
      : senderRef.push();
    const sessionId = transferId ?? transferRef.key;
    if (!sessionId) {
      throw new HttpsError("internal", "Failed to create transfer session");
    }

    const expiresAt = Date.now() + SESSION_TTL_MS;
    await transferRef.set({
      recipientUid,
      recipientDeviceId: recipientDeviceId ?? null,
      senderDeviceId: senderDeviceId ?? null,
      createdAt: admin.database.ServerValue.TIMESTAMP,
      lastActivityAt: admin.database.ServerValue.TIMESTAMP,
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
  },
);

export const KeepTransferSessionAlive = onCall(
  async (request: CallableRequest<KeepTransferSessionAliveRequest>) => {
    const senderId = requireVerifiedUser(request);
    const transferId = request.data?.transferId?.trim();
    if (!transferId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required field: transferId",
      );
    }

    const transferRef = admin
      .database()
      .ref(`transfer_sessions/${senderId}/${transferId}`);
    const snapshot = await transferRef.get();
    if (!snapshot.exists() || snapshot.val() == null) {
      throw new HttpsError("not-found", "Transfer session not found");
    }

    const session = snapshot.val() as {
      expiresAt?: number;
    };
    const now = Date.now();
    const currentExpiresAt =
      typeof session.expiresAt === "number" ? session.expiresAt : 0;
    if (currentExpiresAt > 0 && now > currentExpiresAt) {
      throw new HttpsError(
        "failed-precondition",
        "Transfer session has expired",
      );
    }

    const shouldExtend =
      currentExpiresAt <= 0 ||
      currentExpiresAt - now <= SESSION_EXTENSION_THRESHOLD_MS;
    const nextExpiresAt = shouldExtend
      ? now + SESSION_TTL_MS
      : currentExpiresAt;

    await transferRef.update({
      lastActivityAt: admin.database.ServerValue.TIMESTAMP,
      ...(shouldExtend ? { expiresAt: nextExpiresAt } : {}),
    });

    return {
      transferId,
      expiresAt: nextExpiresAt,
    };
  },
);
