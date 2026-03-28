import * as admin from "firebase-admin";

interface SignalingRateLimitOptions {
  db: admin.database.Database;
  senderId: string;
  senderDeviceId: string;
  recipientUid: string;
  recipientDeviceId: string;
  maxEvents: number;
  windowMs: number;
}

export async function enforceSignalingMessageRateLimit(
  options: SignalingRateLimitOptions
): Promise<boolean> {
  const {
    db,
    senderId,
    senderDeviceId,
    recipientUid,
    recipientDeviceId,
    maxEvents,
    windowMs,
  } = options;
  const rateRef = db.ref(
    `signaling_rate/${senderId}/${senderDeviceId}/${recipientUid}/${recipientDeviceId}`
  );
  const now = Date.now();
  let blocked = false;

  const result = await rateRef.transaction(
    (
      current:
        | {
            windowStart?: number;
            count?: number;
            lastSentAt?: number;
          }
        | null
    ) => {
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

  return !blocked && result.committed;
}
