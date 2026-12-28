import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";
import { HttpsError } from "firebase-functions/v2/https";

/** The most recently seen ones; an account can register any number. */
const MAX_DEVICES = 50;

export async function loadDevices(
  db: admin.database.Database,
  recipientUid: string,
  recipientDeviceId?: string
): Promise<Record<string, Record<string, unknown>>> {
  if (recipientDeviceId) {
    const deviceSnap = await db
      .ref(`users/${recipientUid}/devices/${recipientDeviceId}`)
      .get();
    if (!deviceSnap.exists()) {
      throw new HttpsError(
        "not-found",
        `Device ${recipientDeviceId} not found for ${recipientUid}`
      );
    }
    return { [recipientDeviceId]: deviceSnap.val() as Record<string, unknown> };
  }

  const devicesSnap = await db
    .ref(`users/${recipientUid}/devices`)
    .orderByChild("lastSeen")
    .limitToLast(MAX_DEVICES)
    .get();
  if (!devicesSnap.exists()) {
    logger.warn(`No devices found for recipient ${recipientUid}`);
    return {};
  }
  return devicesSnap.val() as Record<string, Record<string, unknown>>;
}

export function collectTokens(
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

export async function lookupSenderName(senderId: string): Promise<string> {
  try {
    const userRecord = await admin.auth().getUser(senderId);
    return userRecord.displayName ?? userRecord.email ?? "Someone";
  } catch (_) {
    return "Someone";
  }
}

export async function cleanupStaleTokens(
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

    logger.warn(`Stale token for device ${deviceId} - clearing`);
    // An unregistered token means the app was uninstalled; the client hides
    // the device from "My devices" until that installation registers again.
    cleanupTasks.push(
      db.ref(`users/${recipientUid}/devices/${deviceId}/private`).update({
        fcmToken: null,
        appRemovedAt: admin.database.ServerValue.TIMESTAMP,
      })
    );
    cleanupTasks.push(
      db.ref(`users/${recipientUid}/devices/${deviceId}/fcmToken`).remove()
    );
  }

  await Promise.all(cleanupTasks);
}
