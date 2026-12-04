import * as admin from "firebase-admin";
import {
  onCall,
  HttpsError,
  type CallableRequest,
} from "firebase-functions/v2/https";
import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { assertMutualFriends } from "./friend_access";
import { sendTransferRequestPush } from "./transfer_request_push";
import { isWarmupRequest, WARMUP_RESPONSE } from "./warmup";

interface TransferRequestCreate {
  recipientUid: string;
  senderDeviceId?: string;
  recipientDeviceId?: string;
  fileName?: string;
  fileSize?: number;
  senderTransferId?: string;
  files?: Array<{
    fileName: string;
    fileSize: number;
    senderTransferId?: string;
    relativePath?: string;
    sha256?: string;
  }>;
}

const MAX_REQUESTS_PER_MINUTE = 3;
const RATE_WINDOW_MS = 60 * 1000;
const MAX_FILES_PER_REQUEST = 50;
const MAX_TOTAL_BYTES = 2 * 1024 * 1024 * 1024;

export const CreateTransferRequest = onCall(
  async (request: CallableRequest<TransferRequestCreate>) => {
    if (isWarmupRequest(request.data)) return WARMUP_RESPONSE;
    const data = request.data;
    requireAppCheckWhenEnforced(request);
    const senderId = requireVerifiedUser(request);
    const {
      recipientUid,
      senderDeviceId,
      recipientDeviceId,
      fileName,
      fileSize,
      senderTransferId,
      files,
    } = data;
    const fileList = Array.isArray(files) ? files : [];
    const hasFiles = fileList.length > 0;

    validateRequestPayload(
      recipientUid,
      fileName,
      fileSize,
      fileList,
      hasFiles,
    );
    const summary = summarizeFiles(fileName, fileSize, fileList, hasFiles);
    if (senderId === recipientUid) {
      if (!recipientDeviceId?.trim()) {
        throw new HttpsError(
          "invalid-argument",
          "recipientDeviceId is required for same-account requests",
        );
      }
    } else {
      await assertMutualFriends(senderId, recipientUid);
    }

    const db = admin.database();
    await enforceRateLimit(db, senderId, recipientUid);

    const senderName =
      (typeof request.auth?.token.name === "string" &&
        request.auth.token.name) ||
      "Unknown User";
    const requestRef = db.ref(`users/${recipientUid}/transfer_requests`).push();
    const requestId = requestRef.key;
    if (!requestId) {
      throw new HttpsError("internal", "Failed to create request");
    }
    await requestRef.set({
      senderId,
      senderDeviceId: senderDeviceId ?? null,
      senderName,
      recipientUid,
      recipientDeviceId: recipientDeviceId ?? null,
      fileName: summary.name,
      fileSize: summary.size,
      ...(hasFiles
        ? {
            files: fileList,
            fileCount: fileList.length,
            totalSize: summary.total,
          }
        : {}),
      timestamp: admin.database.ServerValue.TIMESTAMP,
      status: "pending",
      senderTransferId: senderTransferId ?? null,
      acceptedDeviceId: null,
      claimedByDeviceId: null,
      claimedAt: null,
      notificationGroupId: requestId,
    });

    // The audit write and the recipient push are independent, so run them
    // together. The push is best-effort and never fails the request.
    const [, push] = await Promise.all([
      db
        .ref(`transfer_request_audit/${recipientUid}/${requestId}`)
        .push()
        .set({
          event: "created",
          actorUid: senderId,
          timestamp: admin.database.ServerValue.TIMESTAMP,
        }),
      sendTransferRequestPush(db, {
        senderId,
        senderName,
        senderDeviceId,
        recipientUid,
        recipientDeviceId:
          senderId === recipientUid ? recipientDeviceId : undefined,
        requestId,
        filename: summary.name,
      }),
    ]);

    return {
      requestId,
      notified: push.sent > 0,
      noRecipientTokens: push.noTokens,
    };
  },
);

function validateRequestPayload(
  recipientUid: string | undefined,
  fileName: string | undefined,
  fileSize: number | undefined,
  fileList: Array<{
    fileName: string;
    fileSize: number;
    senderTransferId?: string;
    relativePath?: string;
    sha256?: string;
  }>,
  hasFiles: boolean,
): void {
  if (
    !recipientUid ||
    (!hasFiles && (!fileName || typeof fileSize !== "number"))
  ) {
    throw new HttpsError(
      "invalid-argument",
      "Missing required fields: recipientUid, fileName, fileSize",
    );
  }
}

function summarizeFiles(
  fileName: string | undefined,
  fileSize: number | undefined,
  fileList: Array<{
    fileName: string;
    fileSize: number;
    senderTransferId?: string;
    relativePath?: string;
    sha256?: string;
  }>,
  hasFiles: boolean,
): { name: string; size: number; total: number } {
  if (!hasFiles) {
    if (!isValidFileSize(fileSize)) {
      throw new HttpsError("invalid-argument", "Invalid fileSize");
    }
    return { name: fileName ?? "file", size: fileSize, total: fileSize };
  }

  if (fileList.length > MAX_FILES_PER_REQUEST) {
    throw new HttpsError(
      "invalid-argument",
      `Too many files. Max ${MAX_FILES_PER_REQUEST} per request.`,
    );
  }

  const total = fileList.reduce((sum, file) => {
    // Empty files are valid (e.g. .gitkeep inside a shared folder).
    if (!file.fileName || !isValidFileSize(file.fileSize)) {
      throw new HttpsError("invalid-argument", "Invalid files payload");
    }
    if (
      file.relativePath !== undefined &&
      typeof file.relativePath !== "string"
    ) {
      throw new HttpsError("invalid-argument", "Invalid relativePath");
    }
    if (file.sha256 !== undefined && typeof file.sha256 !== "string") {
      throw new HttpsError("invalid-argument", "Invalid sha256");
    }
    return sum + file.fileSize;
  }, 0);

  if (total > MAX_TOTAL_BYTES) {
    throw new HttpsError("invalid-argument", "Invalid total file size");
  }

  return {
    name: fileName ?? `${fileList.length} files`,
    size: total,
    total,
  };
}

function isValidFileSize(size: unknown): size is number {
  return (
    typeof size === "number" &&
    Number.isInteger(size) &&
    size >= 0 &&
    size <= MAX_TOTAL_BYTES
  );
}

async function enforceRateLimit(
  db: admin.database.Database,
  senderId: string,
  recipientUid: string,
): Promise<void> {
  const rateRef = db.ref(`transfer_request_rate/${senderId}/${recipientUid}`);
  const now = Date.now();
  let blocked = false;

  const result = await rateRef.transaction(
    (
      current: {
        windowStart?: number;
        count?: number;
        lastSentAt?: number;
      } | null,
    ) => {
      const windowStart =
        typeof current?.windowStart === "number" ? current.windowStart : 0;
      const count = typeof current?.count === "number" ? current.count : 0;

      if (!windowStart || now - windowStart > RATE_WINDOW_MS) {
        return {
          windowStart: now,
          count: 1,
          lastSentAt: now,
        };
      }

      if (count >= MAX_REQUESTS_PER_MINUTE) {
        blocked = true;
        return;
      }

      return {
        windowStart,
        count: count + 1,
        lastSentAt: now,
      };
    },
  );

  if (blocked || !result.committed) {
    throw new HttpsError(
      "resource-exhausted",
      "Too many requests. Please wait and try again.",
    );
  }
}
