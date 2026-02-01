import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

// Initialize Firebase Admin
admin.initializeApp();

interface TransferRequest {
  senderId: string;
  recipientId: string; // This is the Device ID
  filename: string;
}

/**
 * SocialNudge Cloud Function
 * Sends FCM notification for file transfer requests between own devices
 */
export const SocialNudge = functions.https.onCall(
  async (data: TransferRequest, context) => {
    // 1. Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError(
        "unauthenticated",
        "User must be authenticated"
      );
    }

    const {senderId, recipientId, filename} = data;

    // 2. Validate input
    if (!senderId || !recipientId || !filename) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Missing required fields: senderId, recipientId, filename"
      );
    }

    // 3. Ensure sender is the authenticated user (basic security)
    if (senderId !== context.auth.uid) {
      throw new functions.https.HttpsError(
        "permission-denied",
        "Sender ID must match authenticated user"
      );
    }

    try {
      const db = admin.database();
      
      // 4. Get Recipient FCM Token from RTDB
      // Path: users/{uid}/devices/{deviceId}/fcmToken
      const tokenSnapshot = await db
        .ref(`users/${senderId}/devices/${recipientId}/fcmToken`)
        .once("value");

      const fcmToken = tokenSnapshot.val();

      if (!fcmToken) {
        functions.logger.warn(`No FCM token found for device ${recipientId}`);
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Recipient device has no FCM token registered"
        );
      }

      // 5. Send FCM Message
      const message: admin.messaging.Message = {
        token: fcmToken,
        data: {
          type: "transfer_request",
          senderId: senderId,
          filename: filename,
        },
        notification: {
          title: "Incoming File Request",
          body: `Transferring ${filename} to this device`,
        },
        android: {
          priority: "high",
        },
      };

      await admin.messaging().send(message);

      return {
        success: true,
        message: "Social Nudge sent successfully",
      };
    } catch (error: any) {
      functions.logger.error("Social nudge failed:", error);

      // Handle specific FCM errors
      if (error.code === "messaging/registration-token-not-registered" || 
          error.code === "messaging/invalid-registration-token") {
        functions.logger.warn(`Stale token for device ${recipientId}. Clearing.`);
        await admin.database().ref(`users/${senderId}/devices/${recipientId}/fcmToken`).remove();
        
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Recipient device has an invalid FCM token. It has been cleared; please ask them to re-open the app."
        );
      }

      if (error instanceof functions.https.HttpsError) {
        throw error;
      }

      throw new functions.https.HttpsError(
        "internal",
        "Failed to send social nudge",
        error.message || error
      );
    }
  }
);
