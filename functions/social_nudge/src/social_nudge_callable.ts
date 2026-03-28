import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import {
  enforceNearbyDeviceRateLimit,
  writeNearbyAudit,
} from "./nearby_limits";
import {
  TransferAuthorizationMode,
  resolveTransferAuthorization,
} from "./transfer_access";
import {
  cleanupStaleTokens,
  collectTokens,
  loadDevices,
  lookupSenderName,
} from "./social_nudge_helpers";

interface SocialNudgeRequest {
  senderId: string;
  senderDeviceId?: string;
  recipientUid: string;
  recipientDeviceId?: string;
  filename: string;
}

const NEARBY_NUDGE_WINDOW_MS = 60 * 1000;
const MAX_NEARBY_NUDGES_PER_MINUTE = 4;

export const SocialNudge = onCall(
  async (request: CallableRequest<SocialNudgeRequest>) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const data = request.data;
    const { senderId, senderDeviceId, recipientUid, filename, recipientDeviceId } =
      data;
    if (!senderId || !recipientUid || !filename) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields: senderId, recipientUid, filename"
      );
    }

    if (senderId !== request.auth.uid) {
      throw new HttpsError(
        "permission-denied",
        "senderId must match the authenticated user"
      );
    }

    const authorization = await resolveTransferAuthorization({
      senderId,
      senderDeviceId,
      recipientUid,
      recipientDeviceId,
      requireRecipientDevice: senderId === recipientUid,
    });

    if (
      authorization.authorizationMode === TransferAuthorizationMode.friends &&
      recipientDeviceId
    ) {
      logger.info(
        "Ignoring recipientDeviceId for friend nudges (multicast only)."
      );
    }

    const db = admin.database();
    if (authorization.authorizationMode === TransferAuthorizationMode.nearby) {
      await enforceNearbyDeviceRateLimit({
        db,
        kind: "nudge",
        senderUid: senderId,
        recipientUid,
        recipientDeviceId: recipientDeviceId!,
        maxEvents: MAX_NEARBY_NUDGES_PER_MINUTE,
        windowMs: NEARBY_NUDGE_WINDOW_MS,
        errorMessage: "Too many nearby nudges. Please wait and try again.",
      });
    }

    const devices = await loadDevices(
      db,
      recipientUid,
      authorization.authorizationMode === TransferAuthorizationMode.friends
        ? undefined
        : recipientDeviceId
    );
    const tokens = collectTokens(devices);

    if (tokens.length === 0) {
      logger.warn(
        `No FCM tokens available for recipient ${recipientUid}`
      );
      return { success: false, message: "Recipient has no FCM tokens registered" };
    }

    const senderName = await lookupSenderName(senderId);
    const response = await admin.messaging().sendEachForMulticast({
      tokens,
      data: {
        type: "transfer_request",
        senderId,
        recipientUid,
        ...(recipientDeviceId ? { recipientDeviceId } : {}),
        filename,
      },
      notification: {
        title: "Incoming File Request",
        body: `${senderName} wants to send you "${filename}"`,
      },
      android: { priority: "high" },
      apns: { headers: { "apns-priority": "10" } },
    });

    logger.info(
      `Multicast result: ${response.successCount} sent, ${response.failureCount} failed`
    );

    if (authorization.authorizationMode === TransferAuthorizationMode.nearby) {
      await writeNearbyAudit({
        db,
        event: "nudge_sent",
        senderUid: senderId,
        senderDeviceId,
        recipientUid,
        recipientDeviceId: recipientDeviceId!,
        authorizationMode: authorization.authorizationMode,
        networkHintHash: authorization.networkHintHash,
        sent: response.successCount,
        failed: response.failureCount,
      });
    }

    await cleanupStaleTokens(db, recipientUid, devices, response.responses);
    return {
      success: true,
      sent: response.successCount,
      failed: response.failureCount,
      authorizationMode: authorization.authorizationMode,
    };
  }
);
