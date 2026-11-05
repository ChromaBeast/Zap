import * as admin from "firebase-admin";
import { onRequest } from "firebase-functions/v2/https";
import {
  alphaRateBucketId,
  alphaSignupDocId,
  normalizeAlphaEmail,
} from "./alpha_signup_logic";

const RATE_WINDOW_MS = 60 * 60 * 1000;
const RATE_MAX = 10;

/**
 * Public signup for the Play alpha track. Consumer Google Groups have no
 * member API, so this only records the request; export with
 * scripts/export_alpha_testers.js and bulk-add to zap-alpha@googlegroups.com.
 */
export const alphaSignup = onRequest(
  { cors: true, maxInstances: 5 },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ error: "method-not-allowed" });
      return;
    }

    const email = normalizeAlphaEmail(req.body?.email);
    if (!email) {
      res.status(400).json({ error: "invalid-email" });
      return;
    }

    const db = admin.firestore();
    const ip = String(req.headers["x-forwarded-for"] ?? req.ip ?? "")
      .split(",")[0]
      .trim();
    const bucket = db.collection("alpha_signup_rate").doc(alphaRateBucketId(ip));
    const now = Date.now();

    const allowed = await db.runTransaction(async (tx) => {
      const snap = await tx.get(bucket);
      const start = snap.get("windowStart") as number | undefined;
      const count = (snap.get("count") as number | undefined) ?? 0;
      if (!start || now - start > RATE_WINDOW_MS) {
        tx.set(bucket, { windowStart: now, count: 1 });
        return true;
      }
      if (count >= RATE_MAX) return false;
      tx.update(bucket, { count: count + 1 });
      return true;
    });
    if (!allowed) {
      res.status(429).json({ error: "rate-limited" });
      return;
    }

    // create() fails if the address already signed up; both outcomes succeed.
    try {
      await db.collection("alpha_testers").doc(alphaSignupDocId(email)).create({
        email,
        status: "pending",
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e: any) {
      if (e?.code !== 6) throw e; // 6 = ALREADY_EXISTS
    }
    res.status(200).json({ ok: true });
  }
);
