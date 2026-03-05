import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

interface SocialNudgeRequest {
  senderId: string;
  /** UID of the friend to notify (all devices will receive the notification). */
  recipientUid: string;
  filename: string;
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

    const { senderId, recipientUid, filename } = data;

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
    // Self-nudges (own devices) are always allowed.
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
    }

    const db = admin.database();

    // 3. Collect all FCM tokens from devices/$deviceId/private/fcmToken
    //    (private sub-node — only writable/readable by the account owner,
    //     but the Admin SDK bypasses rules so this works from Cloud Functions.)
    const devicesSnap = await db
      .ref(`users/${recipientUid}/devices`)
      .once("value");

    if (!devicesSnap.exists()) {
      functions.logger.warn(`No devices found for recipient ${recipientUid}`);
      return { success: false, message: "Recipient has no registered devices" };
    }

    const devices = devicesSnap.val() as Record<
      string,
      Record<string, unknown>
    >;
    const tokens: string[] = [];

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

    // 5. Multicast to all recipient devices
    const multicastMessage: admin.messaging.MulticastMessage = {
      tokens,
      data: {
        type: "transfer_request",
        senderId,
        recipientUid,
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
