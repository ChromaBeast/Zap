import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";
import { onValueCreated } from "firebase-functions/v2/database";
import { enforceSignalingMessageRateLimit } from "./signaling_limits";

interface SignalPayload {
  type?: unknown;
  senderId?: unknown;
  senderDeviceId?: unknown;
  transferId?: unknown;
  ts?: unknown;
  sdp?: unknown;
  sdpType?: unknown;
  candidate?: unknown;
  sdpMid?: unknown;
  sdpMLineIndex?: unknown;
}

const MAX_SIGNALING_MESSAGES_PER_MINUTE = 120;
const SIGNALING_WINDOW_MS = 60 * 1000;

function isNonEmptyString(value: unknown): value is string {
  return typeof value === "string" && value.trim().length > 0;
}

function isOptionalString(value: unknown): boolean {
  return value === null || value === undefined || typeof value === "string";
}

function isOptionalNumber(value: unknown): boolean {
  return value === null || value === undefined || typeof value === "number";
}

function isValidSignalPayload(payload: SignalPayload): boolean {
  if (
    !isNonEmptyString(payload.type) ||
    !isNonEmptyString(payload.senderId) ||
    !isNonEmptyString(payload.senderDeviceId) ||
    !isNonEmptyString(payload.transferId) ||
    typeof payload.ts !== "number" ||
    payload.ts <= 0
  ) {
    return false;
  }

  if (payload.senderId !== undefined && !isNonEmptyString(payload.senderId)) {
    return false;
  }

  switch (payload.type) {
    case "offer":
    case "answer":
      return (
        isNonEmptyString(payload.sdp) &&
        isNonEmptyString(payload.sdpType) &&
        payload.sdpType === payload.type
      );
    case "candidate":
      return (
        isNonEmptyString(payload.candidate) &&
        isOptionalString(payload.sdpMid) &&
        isOptionalNumber(payload.sdpMLineIndex)
      );
    default:
      return false;
  }
}

export const SignalAbuseGuard = onValueCreated(
  "signaling/{uid}/{deviceId}/{messageId}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return null;
    const payload = snapshot.val() as SignalPayload | null;
    const recipientUid = event.params.uid;
    const recipientDeviceId = event.params.deviceId;

    if (!payload || !isValidSignalPayload(payload)) {
      logger.warn("Dropping malformed signaling message", {
        recipientUid,
        recipientDeviceId,
        messageId: event.params.messageId,
      });
      await snapshot.ref.remove();
      return null;
    }

    const senderId = payload.senderId as string;
    const senderDeviceId = payload.senderDeviceId as string;
    const db = admin.database();
    const allowed = await enforceSignalingMessageRateLimit({
      db,
      senderId,
      senderDeviceId,
      recipientUid,
      recipientDeviceId,
      maxEvents: MAX_SIGNALING_MESSAGES_PER_MINUTE,
      windowMs: SIGNALING_WINDOW_MS,
    });

    if (!allowed) {
      logger.warn("Dropping rate-limited signaling message", {
        senderId,
        senderDeviceId,
        recipientUid,
        recipientDeviceId,
        messageId: event.params.messageId,
      });
      await snapshot.ref.remove();
    }

    return null;
  }
);
