import * as admin from "firebase-admin";
import { HttpsError, onCall } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";

interface NotificationPrefsPayload {
  requestAlertsEnabled?: boolean;
  progressAlertsEnabled?: boolean;
  completionAlertsEnabled?: boolean;
  quietHoursStart?: string;
  quietHoursEnd?: string;
}

export const notification_prefs_upsert_v1 = onCall(
  async (request) => {
    requireAppCheckWhenEnforced(request);
    const uid = requireVerifiedUser(request);
    const data = request.data as NotificationPrefsPayload;
    if (typeof data !== "object" || data == null) {
      throw new HttpsError("invalid-argument", "Payload is required");
    }

    const firestore = admin.firestore();
    await firestore
      .collection("users")
      .doc(uid)
      .collection("private")
      .doc("notificationPrefs")
      .set(
        {
          requestAlertsEnabled: data.requestAlertsEnabled ?? true,
          progressAlertsEnabled: data.progressAlertsEnabled ?? true,
          completionAlertsEnabled: data.completionAlertsEnabled ?? true,
          quietHoursStart: data.quietHoursStart ?? null,
          quietHoursEnd: data.quietHoursEnd ?? null,
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

    return { ok: true };
  }
);

