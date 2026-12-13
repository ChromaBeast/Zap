import * as admin from "firebase-admin";
import { isFunctionsEmulator } from "./emulator";
import { logger } from "firebase-functions/v2";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { isWarmupRequest, WARMUP_RESPONSE } from "./warmup";
import {
  TRANSFER_REQUEST_THREAD_ID,
  transferRequestAlert,
} from "./transfer_request_push";
import {
  TransferAuthorizationMode,
  resolveTransferAuthorization,
} from "./transfer_access";
import { NETWORK_HINT_SECRET, clientNetworkScope } from "./network_hint";
import {
  cleanupStaleTokens,
  collectTokens,
  loadDevices,
  lookupSenderName,
} from "./social_nudge_helpers";
import {
  clampNudgeFilename,
  enforceNudgeRateLimit,
  pendingRequestFileName,
} from "./social_nudge_limits";

interface SocialNudgeRequest {
  senderId: string;
  senderDeviceId?: string;
  recipientUid: string;
  recipientDeviceId?: string;
  requestId?: string;
  filename: string;
}

export const SocialNudge = onCall(
  { secrets: [NETWORK_HINT_SECRET] },
  async (request: CallableRequest<SocialNudgeRequest>) => {
    // Even a warm-up needs a signed-in caller, so anonymous traffic can't
    // spin up instances.
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to continue");
    }
    if (isWarmupRequest(request.data)) return WARMUP_RESPONSE;
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const authenticatedUid = requireVerifiedUser(request);
    const {
      senderId,
      senderDeviceId,
      recipientUid,
      filename,
      recipientDeviceId,
      requestId,
    } =
      data;
    if (!senderId || !recipientUid || typeof filename !== "string" || !filename) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields: senderId, recipientUid, filename"
      );
    }

    if (senderId !== authenticatedUid) {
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
      senderNetworkScope: clientNetworkScope(request.rawRequest),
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
      throw new HttpsError(
        "permission-denied",
        "Only your devices and friends can receive file requests"
      );
    }
    const isFriendNudge =
      authorization.authorizationMode === TransferAuthorizationMode.friends;
    const notifiedName = clampNudgeFilename(
      isFriendNudge
        ? await pendingRequestFileName(senderId, recipientUid, requestId)
        : filename
    );
    await enforceNudgeRateLimit(senderId, recipientUid);
    const payloadRecipientDeviceId =
      authorization.authorizationMode === TransferAuthorizationMode.friends
        ? undefined
        : recipientDeviceId;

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

    if (isFunctionsEmulator()) {
      // FCM is not emulated; never reach the real service from local runs.
      logger.info("Emulator: skipping FCM nudge");
      return {
        success: true,
        sent: 0,
        failed: 0,
        authorizationMode: authorization.authorizationMode,
      };
    }

    const senderName = await lookupSenderName(senderId);
    const response = await admin.messaging().sendEachForMulticast({
      tokens,
      data: {
        type: "transfer_request",
        senderId,
        ...(senderDeviceId ? { senderDeviceId } : {}),
        recipientUid,
        ...(payloadRecipientDeviceId
          ? { recipientDeviceId: payloadRecipientDeviceId }
          : {}),
        ...(requestId ? { requestId } : {}),
        senderName,
        filename: notifiedName,
      },
      android: { priority: "high" },
      apns: {
        headers: { "apns-priority": "10" },
        payload: {
          aps: {
            alert: transferRequestAlert(senderName, notifiedName),
            category: "transfer_request_actions",
            "thread-id": TRANSFER_REQUEST_THREAD_ID,
            sound: "default",
          },
        },
      },
    });

    logger.info(
      `Multicast result: ${response.successCount} sent, ${response.failureCount} failed`
    );

    await cleanupStaleTokens(db, recipientUid, devices, response.responses);
    return {
      success: true,
      sent: response.successCount,
      failed: response.failureCount,
      authorizationMode: authorization.authorizationMode,
    };
  }
);
