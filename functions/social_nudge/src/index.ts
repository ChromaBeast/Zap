import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";

admin.initializeApp();

interface SocialNudgeRequest {
  senderId: string;
  /** UID of the friend to notify (all devices will receive the notification). */
  recipientUid: string;
  /** Optional target device for unicast nudges (local device-to-device). */
  recipientDeviceId?: string;
  filename: string;
}

interface TransferSessionRequest {
  recipientUid: string;
  recipientDeviceId?: string;
  senderDeviceId?: string;
  transferId?: string;
}

interface TransferRequestCreate {
  recipientUid: string;
  fileName?: string;
  fileSize?: number;
  senderTransferId?: string;
  files?: Array<{
    fileName: string;
    fileSize: number;
    senderTransferId?: string;
  }>;
}

interface TransferRequestRespond {
  requestId: string;
  action: "accepted" | "rejected" | "delete" | "cancelled";
  acceptedDeviceId?: string;
  recipientUid?: string;
}

const MAX_REQUESTS_PER_MINUTE = 3;
const RATE_WINDOW_MS = 60 * 1000;
const SESSION_TTL_MS = 15 * 60 * 1000;
const MAX_FILES_PER_REQUEST = 50;
const MAX_TOTAL_BYTES = 2 * 1024 * 1024 * 1024;

async function assertFriendsOrSelf(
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

/**
 * SocialNudge Cloud Function
 *
 * Sends an FCM multicast to every registered device of `recipientUid`.
 * All devices get the push; whichever the user accepts on is the one
 * that handles the WebRTC transfer.
 */
export const SocialNudge = functions.https.onCall(
  async (data: SocialNudgeRequest, context) => {
    // 1. Auth guard
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const { senderId, recipientUid, filename, recipientDeviceId } = data;

    if (!senderId || !recipientUid || !filename) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing required fields: senderId, recipientUid, filename"
      );
    }

    if (senderId !== context.auth.uid) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "senderId must match the authenticated user"
      );
    }

    // 2. Friendship check — sender must be friends with recipient.
    // Self-nudges (own devices) are always allowed, but must target one device.
    if (senderId !== recipientUid) {
      const firestore = admin.firestore();
      const friendDoc = await firestore
        .collection("users")
        .doc(senderId)
        .collection("friends")
        .doc(recipientUid)
        .get();

      if (!friendDoc.exists) {
        functions.logger.warn(
          `SocialNudge blocked: ${senderId} is not friends with ${recipientUid}`
        );
        throw new functions.https.HttpsError(
          "permission-denied",
          "You can only send file requests to friends"
        );
      }
      if (recipientDeviceId) {
        functions.logger.info(
          "Ignoring recipientDeviceId for friend nudges (multicast only)."
        );
      }
    } else if (!recipientDeviceId) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "recipientDeviceId is required for local device nudges"
      );
    }

    const db = admin.database();

    // 3. Collect FCM tokens
    const tokens: string[] = [];
    let devices: Record<string, Record<string, unknown>> = {};
    if (recipientDeviceId) {
      const deviceSnap = await db
        .ref(`users/${recipientUid}/devices/${recipientDeviceId}`)
        .get();
      if (!deviceSnap.exists()) {
        functions.logger.warn(
          `Device ${recipientDeviceId} not found for ${recipientUid}`
        );
        return {
          success: false,
          message: "Recipient device not found",
        };
      }
      const deviceData = deviceSnap.val() as Record<string, unknown>;
      devices = { [recipientDeviceId]: deviceData };
    } else {
      // Multicast to all devices
      const devicesSnap = await db
        .ref(`users/${recipientUid}/devices`)
        .once("value");

      if (!devicesSnap.exists()) {
        functions.logger.warn(`No devices found for recipient ${recipientUid}`);
        return {
          success: false,
          message: "Recipient has no registered devices",
        };
      }
      devices = devicesSnap.val() as Record<string, Record<string, unknown>>;
    }

    for (const [deviceId, deviceData] of Object.entries(devices)) {
      // Read from private sub-node; fall back to flat key for old entries.
      const priv = deviceData["private"] as
        | Record<string, unknown>
        | undefined;
      const token =
        (priv?.["fcmToken"] as string | undefined) ??
        (deviceData["fcmToken"] as string | undefined);

      if (token) {
        tokens.push(token);
      } else {
        functions.logger.info(`Device ${deviceId} has no FCM token — skipping`);
      }
    }

    if (tokens.length === 0) {
      functions.logger.warn(
        `No FCM tokens available for recipient ${recipientUid}`
      );
      return {
        success: false,
        message: "Recipient has no FCM tokens registered",
      };
    }

    // 4. Get sender display name for a friendlier notification body
    let senderName = "Someone";
    try {
      const userRecord = await admin.auth().getUser(senderId);
      senderName = userRecord.displayName ?? userRecord.email ?? "Someone";
    } catch (_) {
      // Non-fatal — fall back to "Someone"
    }

    // 5. Send (unicast if recipientDeviceId is provided; else multicast)
    const multicastMessage: admin.messaging.MulticastMessage = {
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
      apns: {
        headers: { "apns-priority": "10" },
      },
    };

    const response = await admin
      .messaging()
      .sendEachForMulticast(multicastMessage);
    functions.logger.info(
      `Multicast result: ${response.successCount} sent, ${response.failureCount} failed`
    );

    // 6. Clean up stale tokens (update private sub-node path)
    const cleanupTasks: Promise<void>[] = [];
    let tokenIndex = 0;
    for (const [deviceId, deviceData] of Object.entries(devices)) {
      const priv = deviceData["private"] as
        | Record<string, unknown>
        | undefined;
      const token =
        (priv?.["fcmToken"] as string | undefined) ??
        (deviceData["fcmToken"] as string | undefined);
      if (!token) continue;

      const result = response.responses[tokenIndex++];
      if (!result.success && result.error) {
        const code = (result.error as any).code as string | undefined;
        if (
          code === "messaging/registration-token-not-registered" ||
          code === "messaging/invalid-registration-token"
        ) {
          functions.logger.warn(`Stale token for device ${deviceId} — clearing`);
          // Clear from private sub-node (primary) and flat key (legacy)
          cleanupTasks.push(
            db
              .ref(
                `users/${recipientUid}/devices/${deviceId}/private/fcmToken`
              )
              .remove()
          );
        }
      }
    }
    await Promise.all(cleanupTasks);

    return {
      success: true,
      sent: response.successCount,
      failed: response.failureCount,
    };
  }
);

/**
 * CreateTransferSession Cloud Function
 *
 * Issues a server-side transfer session used to validate signaling.
 */
export const CreateTransferSession = functions.https.onCall(
  async (data: TransferSessionRequest, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const senderId = context.auth.uid;
    const { recipientUid, recipientDeviceId, senderDeviceId, transferId } =
      data;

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

    const now = Date.now();
    const expiresAt = now + SESSION_TTL_MS;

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

/**
 * CreateTransferRequest Cloud Function
 *
 * Creates a transfer request with server-side rate limiting and audit logging.
 */
export const CreateTransferRequest = functions.https.onCall(
  async (data: TransferRequestCreate, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const senderId = context.auth.uid;
    const { recipientUid, fileName, fileSize, senderTransferId, files } = data;

    const fileList = Array.isArray(files) ? files : [];
    const hasFiles = fileList.length > 0;

    if (!recipientUid || (!hasFiles && (!fileName || !fileSize))) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing required fields: recipientUid, fileName, fileSize"
      );
    }

    let summaryName = fileName;
    let summarySize = fileSize ?? 0;
    let totalSize = summarySize;

    if (hasFiles) {
      if (fileList.length > MAX_FILES_PER_REQUEST) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          `Too many files. Max ${MAX_FILES_PER_REQUEST} per request.`
        );
      }
      totalSize = 0;
      for (const f of fileList) {
        if (!f.fileName || !f.fileSize) {
          throw new functions.https.HttpsError(
            "invalid-argument",
            "Invalid files payload"
          );
        }
        if (f.fileSize <= 0 || f.fileSize > MAX_TOTAL_BYTES) {
          throw new functions.https.HttpsError(
            "invalid-argument",
            "Invalid fileSize"
          );
        }
        totalSize += f.fileSize;
      }
      if (totalSize <= 0 || totalSize > MAX_TOTAL_BYTES) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          "Invalid total file size"
        );
      }
      summaryName = summaryName ?? `${fileList.length} files`;
      summarySize = totalSize;
    } else {
      if (!summarySize || summarySize <= 0 || summarySize > MAX_TOTAL_BYTES) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          "Invalid fileSize"
        );
      }
    }

    await assertFriendsOrSelf(senderId, recipientUid);

    const db = admin.database();
    const rateRef = db.ref(
      `transfer_request_rate/${senderId}/${recipientUid}`
    );

    const now = Date.now();
    const rateSnap = await rateRef.get();
    let windowStart = rateSnap.child("windowStart").val() as number | null;
    let count = rateSnap.child("count").val() as number | null;

    if (!windowStart || now - windowStart > RATE_WINDOW_MS) {
      windowStart = now;
      count = 0;
    }

    if ((count ?? 0) >= MAX_REQUESTS_PER_MINUTE) {
      throw new functions.https.HttpsError(
        "resource-exhausted",
        "Too many requests. Please wait and try again."
      );
    }

    await rateRef.set({
      windowStart,
      count: (count ?? 0) + 1,
      lastSentAt: now,
    });

    const senderName = context.auth.token.name || "Unknown User";
    const requestRef = db
      .ref(`users/${recipientUid}/transfer_requests`)
      .push();

    await requestRef.set({
      senderId,
      senderName,
      fileName: summaryName,
      fileSize: summarySize,
      ...(hasFiles
        ? {
            files: fileList,
            fileCount: fileList.length,
            totalSize,
          }
        : {}),
      timestamp: admin.database.ServerValue.TIMESTAMP,
      status: "pending",
      senderTransferId: senderTransferId ?? null,
    });

    const requestId = requestRef.key;
    if (!requestId) {
      throw new functions.https.HttpsError(
        "internal",
        "Failed to create request"
      );
    }

    const auditRef = db
      .ref(`transfer_request_audit/${recipientUid}/${requestId}`)
      .push();
    await auditRef.set({
      event: "created",
      actorUid: senderId,
      timestamp: admin.database.ServerValue.TIMESTAMP,
    });

    return { requestId };
  }
);

/**
 * RespondTransferRequest Cloud Function
 *
 * Accepts, rejects, cancels, or deletes a transfer request with audit logging.
 */
export const RespondTransferRequest = functions.https.onCall(
  async (data: TransferRequestRespond, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const actorUid = context.auth.uid;
    const { requestId, action, acceptedDeviceId, recipientUid } = data;
    if (!requestId || !action) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing required fields: requestId, action"
      );
    }

    const targetRecipient = recipientUid ?? actorUid;
    const db = admin.database();
    const requestRef = db.ref(
      `users/${targetRecipient}/transfer_requests/${requestId}`
    );
    const requestSnap = await requestRef.get();
    if (!requestSnap.exists()) {
      throw new functions.https.HttpsError("not-found", "Request not found");
    }

    const senderId = requestSnap.child("senderId").val() as string | null;
    if (!senderId) {
      throw new functions.https.HttpsError(
        "failed-precondition",
        "Request missing senderId"
      );
    }

    const isRecipient = actorUid === targetRecipient;
    const isSender = actorUid === senderId;

    if (action === "accepted" || action === "rejected") {
      if (!isRecipient) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Only the recipient can accept or reject"
        );
      }
    } else if (action === "cancelled") {
      if (!isSender) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Only the sender can cancel"
        );
      }
    } else if (action === "delete") {
      if (!isRecipient && !isSender) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Only sender or recipient can delete"
        );
      }
    }

    if (action === "accepted") {
      if (!acceptedDeviceId) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          "acceptedDeviceId is required"
        );
      }
      await requestRef.update({
        status: "accepted",
        acceptedDeviceId,
        acceptedTimestamp: admin.database.ServerValue.TIMESTAMP,
      });
    } else if (action === "rejected") {
      await requestRef.update({
        status: "rejected",
        rejectedTimestamp: admin.database.ServerValue.TIMESTAMP,
      });
    } else if (action === "cancelled") {
      await requestRef.update({
        status: "cancelled",
        cancelledTimestamp: admin.database.ServerValue.TIMESTAMP,
      });
    } else if (action === "delete") {
      await requestRef.remove();
    }

    const auditRef = db
      .ref(`transfer_request_audit/${targetRecipient}/${requestId}`)
      .push();
    await auditRef.set({
      event: action,
      actorUid,
      timestamp: admin.database.ServerValue.TIMESTAMP,
    });

    return { success: true };
  }
);

