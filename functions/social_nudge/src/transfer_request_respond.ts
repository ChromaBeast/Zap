import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { transitionTransferRequest } from "./transfer_request_transition";

interface TransferRequestRespond {
  requestId: string;
  action: "accepted" | "rejected" | "delete" | "cancelled";
  acceptedDeviceId?: string;
  acceptedSenderTransferIds?: string[];
  recipientUid?: string;
}

export const RespondTransferRequest = onCall(
  async (request: CallableRequest<TransferRequestRespond>) => {
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const actorUid = requireVerifiedUser(request);
    const {
      requestId,
      action,
      acceptedDeviceId,
      acceptedSenderTransferIds,
      recipientUid,
    } = data;
    if (!requestId || !action) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields: requestId, action"
      );
    }

    const targetRecipient = recipientUid ?? actorUid;
    const db = admin.database();
    const requestRef = db.ref(`users/${targetRecipient}/transfer_requests/${requestId}`);
    const requestSnap = await requestRef.get();
    if (!requestSnap.exists()) {
      throw new HttpsError("not-found", "Request not found");
    }

    const senderId = requestSnap.child("senderId").val() as string | null;
    if (!senderId) {
      throw new HttpsError(
        "failed-precondition",
        "Request missing senderId"
      );
    }

    assertAllowedAction(actorUid, targetRecipient, senderId, action);
    if (action === "accepted" && !acceptedDeviceId) {
      throw new HttpsError(
        "invalid-argument",
        "acceptedDeviceId is required"
      );
    }
    if (
      acceptedSenderTransferIds !== undefined &&
      (!Array.isArray(acceptedSenderTransferIds) ||
        acceptedSenderTransferIds.some(
          (value) => typeof value !== "string" || value.length === 0
        ))
    ) {
      throw new HttpsError(
        "invalid-argument",
        "acceptedSenderTransferIds must be a list of strings"
      );
    }

    await transitionTransferRequest({
      requestRef,
      action,
      acceptedDeviceId,
      acceptedSenderTransferIds,
    });
    await db.ref(`transfer_request_audit/${targetRecipient}/${requestId}`).push().set({
      event: action,
      actorUid,
      timestamp: admin.database.ServerValue.TIMESTAMP,
    });

    return { success: true };
  }
);

function assertAllowedAction(
  actorUid: string,
  targetRecipient: string,
  senderId: string,
  action: TransferRequestRespond["action"]
): void {
  const isRecipient = actorUid === targetRecipient;
  const isSender = actorUid === senderId;

  if ((action === "accepted" || action === "rejected") && !isRecipient) {
    throw new HttpsError(
      "permission-denied",
      "Only the recipient can accept or reject"
    );
  }

  if (action === "cancelled" && !isSender) {
    throw new HttpsError(
      "permission-denied",
      "Only the sender can cancel"
    );
  }

  if (action === "delete" && !isRecipient && !isSender) {
    throw new HttpsError(
      "permission-denied",
      "Only sender or recipient can delete"
    );
  }
}
