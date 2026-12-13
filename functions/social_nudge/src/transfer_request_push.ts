import * as admin from "firebase-admin";
import { isFunctionsEmulator } from "./emulator";
import { logger } from "firebase-functions/v2";
import {
  cleanupStaleTokens,
  collectTokens,
  loadDevices,
} from "./social_nudge_helpers";

export interface TransferRequestPushInput {
  senderId: string;
  senderName: string;
  senderDeviceId?: string;
  recipientUid: string;
  /** Only set for same-account sends; friend pushes go to every device. */
  recipientDeviceId?: string;
  requestId?: string;
  filename: string;
}

export interface TransferRequestPushResult {
  sent: number;
  failed: number;
  noTokens: boolean;
}

/** Groups request alerts together on iOS; matches the app's local thread. */
export const TRANSFER_REQUEST_THREAD_ID = "zap.transfer_requests";

/**
 * iOS alert text for a transfer request. Android pushes are data-only and the
 * app renders them in the user's language; keep this wording in sync with the
 * app's "{p0} wants to send you a file" string.
 */
export function transferRequestAlert(
  senderName: string,
  filename: string
): { title: string; body: string } {
  const name = senderName.trim();
  return {
    title: name ? `${name} wants to send you a file` : "Incoming file request",
    body: filename,
  };
}

export function buildTransferRequestMessage(
  tokens: string[],
  input: TransferRequestPushInput
): admin.messaging.MulticastMessage {
  const { senderId, senderName, senderDeviceId, recipientUid, requestId } =
    input;
  return {
    tokens,
    data: {
      type: "transfer_request",
      senderId,
      ...(senderDeviceId ? { senderDeviceId } : {}),
      recipientUid,
      ...(input.recipientDeviceId
        ? { recipientDeviceId: input.recipientDeviceId }
        : {}),
      ...(requestId ? { requestId } : {}),
      senderName,
      filename: input.filename,
    },
    android: { priority: "high" },
    apns: {
      headers: { "apns-priority": "10" },
      payload: {
        aps: {
          alert: transferRequestAlert(senderName, input.filename),
          category: "transfer_request_actions",
          "thread-id": TRANSFER_REQUEST_THREAD_ID,
          sound: "default",
        },
      },
    },
  };
}

/**
 * Pushes a transfer-request notification to the recipient's devices.
 * Never throws: a push failure must not fail the request that triggered it.
 */
export async function sendTransferRequestPush(
  db: admin.database.Database,
  input: TransferRequestPushInput
): Promise<TransferRequestPushResult> {
  try {
    const devices = await loadDevices(
      db,
      input.recipientUid,
      input.recipientDeviceId
    );
    const tokens = collectTokens(devices);
    if (tokens.length === 0) {
      logger.warn(
        `No FCM tokens available for recipient ${input.recipientUid}`
      );
      return { sent: 0, failed: 0, noTokens: true };
    }
    if (isFunctionsEmulator()) {
      // FCM is not emulated; never reach the real service from local runs.
      logger.info("Emulator: skipping FCM transfer request push");
      return { sent: 0, failed: 0, noTokens: false };
    }
    const response = await admin
      .messaging()
      .sendEachForMulticast(buildTransferRequestMessage(tokens, input));
    await cleanupStaleTokens(
      db,
      input.recipientUid,
      devices,
      response.responses
    );
    return {
      sent: response.successCount,
      failed: response.failureCount,
      noTokens: false,
    };
  } catch (error) {
    logger.error("Transfer request push failed", error);
    return { sent: 0, failed: 0, noTokens: false };
  }
}
