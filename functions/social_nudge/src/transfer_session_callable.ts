import * as admin from "firebase-admin";
import { randomBytes } from "node:crypto";
import {
  onCall,
  HttpsError,
  type CallableRequest,
} from "firebase-functions/v2/https";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { isWarmupRequest, WARMUP_RESPONSE } from "./warmup";
import {
  enforceNearbyDeviceRateLimit,
  writeNearbyAudit,
} from "./nearby_limits";
import { resolveTransferAuthorization } from "./transfer_access";
import { NETWORK_HINT_SECRET, clientNetworkScope } from "./network_hint";
import { areMutualFriends, isBlockedEitherWay } from "./friend_access";
import { MAX_SESSION_LIFETIME_MS } from "./transfer_session_cleanup";
import { claimAcceptedRequest, releaseAcceptedRequest } from "./accepted_request";
import {
  enforceCallableRateLimit,
  TRANSFER_SESSION_CREATE_WINDOWS,
  TRANSFER_SESSION_TOUCH_WINDOWS,
} from "./callable_rate_limit";
import { requireDatabaseKey } from "./database_key";

interface TransferSessionRequest {
  recipientUid: string;
  recipientDeviceId?: string;
  senderDeviceId?: string;
  transferId?: string;
  friendRequestId?: string;
}

interface KeepTransferSessionAliveRequest {
  transferId: string;
}

interface CancelTransferSessionRequest {
  transferId: string;
}

const SESSION_TTL_MS = 2 * 60 * 60 * 1000;
const SESSION_EXTENSION_THRESHOLD_MS = 30 * 60 * 1000;
const NEARBY_SESSION_WINDOW_MS = 60 * 1000;
const MAX_NEARBY_SESSIONS_PER_MINUTE = 6;

export const CreateTransferSession = onCall(
  { secrets: [NETWORK_HINT_SECRET] },
  async (request: CallableRequest<TransferSessionRequest>) => {
    if (isWarmupRequest(request.data)) return WARMUP_RESPONSE;
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const senderId = requireVerifiedUser(request);
    const { recipientUid, recipientDeviceId, senderDeviceId, transferId, friendRequestId } =
      data;
    if (!recipientUid || !recipientDeviceId || !senderDeviceId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields: recipientUid, recipientDeviceId, senderDeviceId",
      );
    }
    // All of these become database paths.
    requireDatabaseKey(recipientUid, "recipientUid");
    requireDatabaseKey(recipientDeviceId, "recipientDeviceId");
    requireDatabaseKey(senderDeviceId, "senderDeviceId");
    if (transferId) requireDatabaseKey(transferId, "transferId");
    if (friendRequestId) requireDatabaseKey(friendRequestId, "friendRequestId");
    await enforceCallableRateLimit({
      uid: senderId,
      bucket: "transfer_session_create",
      windows: TRANSFER_SESSION_CREATE_WINDOWS,
    });

    const db = admin.database();
    const authorization = await resolveTransferAuthorization({
      senderId,
      recipientUid,
      recipientDeviceId,
      senderDeviceId,
      senderNetworkScope: clientNetworkScope(request.rawRequest),
      requireRecipientDevice: true,
    });
    if (friendRequestId && authorization.authorizationMode !== "friends") {
      throw new HttpsError("permission-denied", "Friend request required");
    }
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
    const sessionId = transferId || transferRef.key;
    if (!sessionId) {
      throw new HttpsError("internal", "Failed to create transfer session");
    }
    const acceptedTransferIds = friendRequestId
      ? await claimAcceptedRequest({
          db,
          senderId,
          recipientUid,
          recipientDeviceId,
          friendRequestId,
          sessionId,
        })
      : null;

    const expiresAt = Date.now() + SESSION_TTL_MS;
    const lanSecret = authorization.authorizationMode === "friends"
      ? randomBytes(32).toString("base64url")
      : null;
    const session = {
      senderUid: senderId,
      recipientUid,
      recipientDeviceId: recipientDeviceId ?? null,
      senderDeviceId: senderDeviceId ?? null,
      createdAt: admin.database.ServerValue.TIMESTAMP,
      lastActivityAt: admin.database.ServerValue.TIMESTAMP,
      expiresAt,
      status: "pending",
      authorizationMode: authorization.authorizationMode,
      networkHintHash: authorization.networkHintHash ?? null,
      lanSecret,
      friendRequestId: friendRequestId ?? null,
      lanAcceptedTransferIds: acceptedTransferIds,
    };
    try {
      await transferRef.set(session);
    } catch (error) {
      if (friendRequestId) {
        await releaseAcceptedRequest({
          db,
          recipientUid,
          friendRequestId,
          sessionId,
          sessionRef: transferRef,
        });
      }
      throw error;
    }
    // A block or unfriend that landed since the check above has already swept
    // this pair's sessions and would have missed the one just written.
    await endSessionIfRelationshipLost(
      transferRef,
      senderId,
      recipientUid,
      authorization.authorizationMode,
    );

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
      lanSecret,
    };
  },
);

export const KeepTransferSessionAlive = onCall(
  async (request: CallableRequest<KeepTransferSessionAliveRequest>) => {
    requireAppCheckWhenEnforced(request);
    const senderId = requireVerifiedUser(request);
    const transferId = trimmedId(request.data?.transferId);
    if (!transferId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required field: transferId",
      );
    }
    requireDatabaseKey(transferId, "transferId");
    await enforceCallableRateLimit({
      uid: senderId,
      bucket: "transfer_session_touch",
      windows: TRANSFER_SESSION_TOUCH_WINDOWS,
    });

    const transferRef = admin
      .database()
      .ref(`transfer_sessions/${senderId}/${transferId}`);
    const snapshot = await transferRef.get();
    if (!snapshot.exists() || snapshot.val() == null) {
      throw new HttpsError("not-found", "Transfer session not found");
    }

    const session = snapshot.val() as {
      expiresAt?: number;
      createdAt?: number;
      recipientUid?: string;
      authorizationMode?: string;
    };
    const now = Date.now();
    const currentExpiresAt =
      typeof session.expiresAt === "number" ? session.expiresAt : 0;
    const createdAt =
      typeof session.createdAt === "number" ? session.createdAt : 0;
    if (
      (currentExpiresAt > 0 && now > currentExpiresAt) ||
      (createdAt > 0 && now - createdAt > MAX_SESSION_LIFETIME_MS)
    ) {
      throw new HttpsError(
        "failed-precondition",
        "Transfer session has expired",
      );
    }

    // Keeping a session alive must not outlast the relationship it was
    // granted for: a block, or an unfriend on a friends session, ends it.
    if (session.recipientUid) {
      await endSessionIfRelationshipLost(
        transferRef,
        senderId,
        session.recipientUid,
        session.authorizationMode,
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

function trimmedId(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}

/** Removes the session and refuses when a block or unfriend ended its basis. */
async function endSessionIfRelationshipLost(
  transferRef: admin.database.Reference,
  senderId: string,
  recipientUid: string,
  authorizationMode: string | undefined,
): Promise<void> {
  if (recipientUid === senderId) return;
  const blocked = await isBlockedEitherWay(senderId, recipientUid);
  const lostFriendship =
    authorizationMode === "friends" &&
    !(await areMutualFriends(senderId, recipientUid));
  if (!blocked && !lostFriendship) return;
  await transferRef.remove();
  throw new HttpsError(
    "permission-denied",
    "This transfer is no longer allowed",
  );
}

/**
 * Removes one of the caller's own sessions, e.g. after a friend LAN attempt
 * failed before sending anything. The path is scoped to the caller's uid, so
 * nobody can cancel another sender's session. Idempotent: a missing or
 * already-expired session is reported as not cancelled rather than an error.
 */
export const CancelTransferSession = onCall(
  async (request: CallableRequest<CancelTransferSessionRequest>) => {
    requireAppCheckWhenEnforced(request);
    const senderId = requireVerifiedUser(request);
    const transferId = trimmedId(request.data?.transferId);
    if (!transferId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required field: transferId",
      );
    }
    requireDatabaseKey(transferId, "transferId");
    await enforceCallableRateLimit({
      uid: senderId,
      bucket: "transfer_session_touch",
      windows: TRANSFER_SESSION_TOUCH_WINDOWS,
    });

    const transferRef = admin
      .database()
      .ref(`transfer_sessions/${senderId}/${transferId}`);
    const snapshot = await transferRef.get();
    if (!snapshot.exists() || snapshot.val() == null) {
      return { transferId, cancelled: false };
    }
    await transferRef.remove();
    return { transferId, cancelled: true };
  },
);
