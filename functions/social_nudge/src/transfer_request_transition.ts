import * as admin from "firebase-admin";
import { HttpsError } from "firebase-functions/v2/https";

type RequestAction = "accepted" | "rejected" | "delete" | "cancelled";

interface TransferRequestRecord {
  status?: string;
  acceptedDeviceId?: string | null;
  claimedByDeviceId?: string | null;
  acceptedSenderTransferIds?: string[] | null;
  acceptedTimestamp?: number;
  claimedAt?: number;
  rejectedTimestamp?: number;
  cancelledTimestamp?: number;
  expiresAt?: number | null;
  [key: string]: unknown;
}

interface TransitionParams {
  requestRef: admin.database.Reference;
  action: RequestAction;
  acceptedDeviceId?: string;
  acceptedSenderTransferIds?: string[];
}

interface TransitionResult {
  finalStatus: string | null;
}

const TERMINAL_REQUEST_RETENTION_MS = 2 * 60 * 1000;

export async function transitionTransferRequest(
  params: TransitionParams,
): Promise<TransitionResult> {
  const { requestRef, action, acceptedDeviceId, acceptedSenderTransferIds } =
    params;
  const now = Date.now();

  const result = await requestRef.transaction(
    (current: TransferRequestRecord | null) => {
      if (current === null) {
        return current;
      }

      const status = current.status ?? "pending";

      if (action === "delete") {
        return null;
      }

      if (action === "accepted") {
        if (
          status === "accepted" &&
          current.acceptedDeviceId === acceptedDeviceId
        ) {
          return current;
        }
        if (status !== "pending") {
          return;
        }
        return {
          ...current,
          status: "accepted",
          acceptedDeviceId: acceptedDeviceId ?? null,
          claimedByDeviceId: acceptedDeviceId ?? null,
          acceptedSenderTransferIds: acceptedSenderTransferIds ?? null,
          acceptedTimestamp: now,
          claimedAt: now,
          expiresAt: now + TERMINAL_REQUEST_RETENTION_MS,
        };
      }

      if (action === "rejected") {
        if (status === "rejected") {
          return current;
        }
        if (status !== "pending") {
          return;
        }
        return {
          ...current,
          status: "rejected",
          rejectedTimestamp: now,
          expiresAt: now + TERMINAL_REQUEST_RETENTION_MS,
        };
      }

      if (action === "cancelled") {
        if (status === "cancelled") {
          return current;
        }
        if (status !== "pending") {
          return;
        }
        return {
          ...current,
          status: "cancelled",
          cancelledTimestamp: now,
          expiresAt: now + TERMINAL_REQUEST_RETENTION_MS,
        };
      }

      return current;
    },
  );

  if (!result.snapshot.exists() && action !== "delete") {
    throw new HttpsError("not-found", "Request not found");
  }

  if (!result.committed) {
    const finalStatus = result.snapshot.child("status").val() as string | null;
    throw new HttpsError(
      "failed-precondition",
      `Request is no longer pending (current status: ${finalStatus ?? "unknown"})`,
    );
  }

  const finalStatus =
    action === "delete"
      ? null
      : ((result.snapshot.child("status").val() as string | null) ?? action);

  return { finalStatus };
}
