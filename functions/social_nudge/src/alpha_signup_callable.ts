import * as admin from "firebase-admin";
import { onRequest } from "firebase-functions/v2/https";
import { monitorAppCheckRequest } from "./app_check_request";
import {
  alphaClientAddress,
  alphaRateBucketId,
  alphaSignupDocId,
  isVouchedByProxy,
  normalizeAlphaEmail,
} from "./alpha_signup_logic";

const RATE_WINDOW_MS = 60 * 60 * 1000;
const RATE_MAX = 10;
/** Hourly, per share. Bounds bulk enrolment however many addresses a caller rotates through. */
const GLOBAL_RATE_MAX = 300;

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

    // Log-only: the website proxy has no App Check token and must keep working.
    await monitorAppCheckRequest(req, "alphaSignup");

    // The website checks origin and consent before it calls; anyone else can
    // skip both. Off until both sides hold ALPHA_SIGNUP_PROXY_SECRET, because
    // turning it on earlier would refuse the website too.
    const proxySecret = process.env.ALPHA_SIGNUP_PROXY_SECRET;
    const vouched = isVouchedByProxy(req.headers, proxySecret);
    if (process.env.ALPHA_SIGNUP_REQUIRE_PROXY === "true" && !vouched) {
      res.status(403).json({ error: "forbidden" });
      return;
    }

    const email = normalizeAlphaEmail(req.body?.email);
    if (!email) {
      res.status(400).json({ error: "invalid-email" });
      return;
    }

    const db = admin.firestore();
    const ip = alphaClientAddress(
      req.headers,
      req.ip,
      proxySecret
    );
    const rates = db.collection("alpha_signup_rate");
    const buckets = [
      { ref: rates.doc(alphaRateBucketId(ip)), max: RATE_MAX },
      // Direct callers cannot use up the website's share.
      { ref: rates.doc(vouched ? "website" : "all"), max: GLOBAL_RATE_MAX },
    ];
    const now = Date.now();

    const allowed = await db.runTransaction(async (tx) => {
      const snaps = await Promise.all(buckets.map((b) => tx.get(b.ref)));
      const next = snaps.map((snap, i) => {
        const start = snap.get("windowStart") as number | undefined;
        const count = (snap.get("count") as number | undefined) ?? 0;
        return !start || now - start > RATE_WINDOW_MS
          ? { windowStart: now, count: 1, over: false }
          : { windowStart: start, count: count + 1, over: count >= buckets[i].max };
      });
      if (next.some((n) => n.over)) return false;
      next.forEach((n, i) =>
        tx.set(buckets[i].ref, { windowStart: n.windowStart, count: n.count })
      );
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
