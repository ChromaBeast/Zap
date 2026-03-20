import * as functions from "firebase-functions/v1";
import * as admin from "firebase-admin";
import { assertFriendsOrSelf } from "./friend_access";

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

const MAX_REQUESTS_PER_MINUTE = 3;
const RATE_WINDOW_MS = 60 * 1000;
const MAX_FILES_PER_REQUEST = 50;
const MAX_TOTAL_BYTES = 2 * 1024 * 1024 * 1024;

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

    validateRequestPayload(recipientUid, fileName, fileSize, fileList, hasFiles);
    const summary = summarizeFiles(fileName, fileSize ?? 0, fileList, hasFiles);
    await assertFriendsOrSelf(senderId, recipientUid);

    const db = admin.database();
    await enforceRateLimit(db, senderId, recipientUid);

    const senderName = context.auth.token.name || "Unknown User";
    const requestRef = db.ref(`users/${recipientUid}/transfer_requests`).push();
    await requestRef.set({
      senderId,
      senderName,
      fileName: summary.name,
      fileSize: summary.size,
      ...(hasFiles
        ? { files: fileList, fileCount: fileList.length, totalSize: summary.total }
        : {}),
      timestamp: admin.database.ServerValue.TIMESTAMP,
      status: "pending",
      senderTransferId: senderTransferId ?? null,
    });

    const requestId = requestRef.key;
    if (!requestId) {
      throw new functions.https.HttpsError("internal", "Failed to create request");
    }

    await db.ref(`transfer_request_audit/${recipientUid}/${requestId}`).push().set({
      event: "created",
      actorUid: senderId,
      timestamp: admin.database.ServerValue.TIMESTAMP,
    });

    return { requestId };
  }
);

function validateRequestPayload(
  recipientUid: string | undefined,
  fileName: string | undefined,
  fileSize: number | undefined,
  fileList: Array<{ fileName: string; fileSize: number }>,
  hasFiles: boolean
): void {
  if (!recipientUid || (!hasFiles && (!fileName || !fileSize))) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Missing required fields: recipientUid, fileName, fileSize"
    );
  }
}

function summarizeFiles(
  fileName: string | undefined,
  fileSize: number,
  fileList: Array<{ fileName: string; fileSize: number }>,
  hasFiles: boolean
): { name: string; size: number; total: number } {
  if (!hasFiles) {
    if (!fileSize || fileSize <= 0 || fileSize > MAX_TOTAL_BYTES) {
      throw new functions.https.HttpsError("invalid-argument", "Invalid fileSize");
    }
    return { name: fileName ?? "file", size: fileSize, total: fileSize };
  }

  if (fileList.length > MAX_FILES_PER_REQUEST) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      `Too many files. Max ${MAX_FILES_PER_REQUEST} per request.`
    );
  }

  const total = fileList.reduce((sum, file) => {
    if (!file.fileName || !file.fileSize || file.fileSize > MAX_TOTAL_BYTES) {
      throw new functions.https.HttpsError("invalid-argument", "Invalid files payload");
    }
    return sum + file.fileSize;
  }, 0);

  if (total <= 0 || total > MAX_TOTAL_BYTES) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "Invalid total file size"
    );
  }

  return {
    name: fileName ?? `${fileList.length} files`,
    size: total,
    total,
  };
}

async function enforceRateLimit(
  db: admin.database.Database,
  senderId: string,
  recipientUid: string
): Promise<void> {
  const rateRef = db.ref(`transfer_request_rate/${senderId}/${recipientUid}`);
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
}
