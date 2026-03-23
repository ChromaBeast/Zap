import * as admin from "firebase-admin";
import * as functions from "firebase-functions/v1";

interface NearbyRateLimitOptions {
  db: admin.database.Database;
  kind: "nudge" | "session";
  senderUid: string;
  recipientUid: string;
  recipientDeviceId: string;
  maxEvents: number;
  windowMs: number;
  errorMessage: string;
}

interface NearbyAuditOptions {
  db: admin.database.Database;
  event: string;
  senderUid: string;
  recipientUid: string;
  recipientDeviceId: string;
  senderDeviceId?: string;
  authorizationMode?: string;
  networkHintHash?: string;
  transferId?: string;
  sent?: number;
  failed?: number;
  detail?: string;
}

export async function enforceNearbyDeviceRateLimit(
  options: NearbyRateLimitOptions
): Promise<void> {
  const {
    db,
    kind,
    senderUid,
    recipientUid,
    recipientDeviceId,
    maxEvents,
    windowMs,
    errorMessage,
  } = options;
  const rateRef = db.ref(
    `nearby_rate/${kind}/${senderUid}/${recipientUid}/${recipientDeviceId}`
  );
  const now = Date.now();
  let blocked = false;

  const result = await rateRef.transaction(
    (current:
      | {
          windowStart?: number;
          count?: number;
          lastSentAt?: number;
        }
      | null) => {
      const windowStart =
        typeof current?.windowStart === "number" ? current.windowStart : 0;
      const count = typeof current?.count === "number" ? current.count : 0;

      if (!windowStart || now - windowStart > windowMs) {
        return {
          windowStart: now,
          count: 1,
          lastSentAt: now,
        };
      }

      if (count >= maxEvents) {
        blocked = true;
        return;
      }

      return {
        windowStart,
        count: count + 1,
        lastSentAt: now,
      };
    }
  );

  if (blocked || !result.committed) {
    throw new functions.https.HttpsError("resource-exhausted", errorMessage);
  }
}

export async function writeNearbyAudit(
  options: NearbyAuditOptions
): Promise<void> {
  const {
    db,
    event,
    senderUid,
    recipientUid,
    recipientDeviceId,
    senderDeviceId,
    authorizationMode,
    networkHintHash,
    transferId,
    sent,
    failed,
    detail,
  } = options;

  await db.ref(`nearby_audit/${recipientUid}/${recipientDeviceId}`).push().set({
    event,
    senderUid,
    senderDeviceId: senderDeviceId ?? null,
    authorizationMode: authorizationMode ?? null,
    networkHintHash: networkHintHash ?? null,
    transferId: transferId ?? null,
    sent: sent ?? null,
    failed: failed ?? null,
    detail: detail ?? null,
    timestamp: admin.database.ServerValue.TIMESTAMP,
  });
}
