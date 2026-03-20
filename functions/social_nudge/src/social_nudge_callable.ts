import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";

interface SocialNudgeRequest {
  senderId: string;
  recipientUid: string;
  recipientDeviceId?: string;
  filename: string;
}

export const SocialNudge = functions.https.onCall(
  async (data: SocialNudgeRequest, context) => {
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
    const devices = await loadDevices(db, recipientUid, recipientDeviceId);
    const tokens = collectTokens(devices);

    if (tokens.length === 0) {
      functions.logger.warn(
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

    functions.logger.info(
      `Multicast result: ${response.successCount} sent, ${response.failureCount} failed`
    );

    await cleanupStaleTokens(db, recipientUid, devices, response.responses);
    return {
      success: true,
      sent: response.successCount,
      failed: response.failureCount,
    };
  }
);

async function loadDevices(
  db: admin.database.Database,
  recipientUid: string,
  recipientDeviceId?: string
): Promise<Record<string, Record<string, unknown>>> {
  if (recipientDeviceId) {
    const deviceSnap = await db
      .ref(`users/${recipientUid}/devices/${recipientDeviceId}`)
      .get();
    if (!deviceSnap.exists()) {
      functions.logger.warn(
        `Device ${recipientDeviceId} not found for ${recipientUid}`
      );
      return {};
    }
    return { [recipientDeviceId]: deviceSnap.val() as Record<string, unknown> };
  }

  const devicesSnap = await db.ref(`users/${recipientUid}/devices`).once("value");
  if (!devicesSnap.exists()) {
    functions.logger.warn(`No devices found for recipient ${recipientUid}`);
    return {};
  }
  return devicesSnap.val() as Record<string, Record<string, unknown>>;
}

function collectTokens(
  devices: Record<string, Record<string, unknown>>
): string[] {
  return Object.entries(devices)
    .map(([, data]) => {
      const priv = data["private"] as Record<string, unknown> | undefined;
      return (
        (priv?.["fcmToken"] as string | undefined) ??
        (data["fcmToken"] as string | undefined)
      );
    })
    .filter((token): token is string => Boolean(token));
}

async function lookupSenderName(senderId: string): Promise<string> {
  try {
    const userRecord = await admin.auth().getUser(senderId);
    return userRecord.displayName ?? userRecord.email ?? "Someone";
  } catch (_) {
    return "Someone";
  }
}

async function cleanupStaleTokens(
  db: admin.database.Database,
  recipientUid: string,
  devices: Record<string, Record<string, unknown>>,
  responses: admin.messaging.SendResponse[]
): Promise<void> {
  const cleanupTasks: Promise<void>[] = [];
  let tokenIndex = 0;

  for (const [deviceId, data] of Object.entries(devices)) {
    const priv = data["private"] as Record<string, unknown> | undefined;
    const token =
      (priv?.["fcmToken"] as string | undefined) ??
      (data["fcmToken"] as string | undefined);
    if (!token) continue;

    const result = responses[tokenIndex++];
    const code = (result.error as { code?: string } | undefined)?.code;
    if (
      result.success ||
      (code !== "messaging/registration-token-not-registered" &&
        code !== "messaging/invalid-registration-token")
    ) {
      continue;
    }

    functions.logger.warn(`Stale token for device ${deviceId} - clearing`);
    cleanupTasks.push(
      db.ref(`users/${recipientUid}/devices/${deviceId}/private/fcmToken`).remove()
    );
    cleanupTasks.push(
      db.ref(`users/${recipientUid}/devices/${deviceId}/fcmToken`).remove()
    );
  }

  await Promise.all(cleanupTasks);
}
