import * as admin from "firebase-admin";
import { onCall } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";

const LIST_LIMIT = 500;

/** Device fields that are delivery addresses, not the user's own data. */
const DEVICE_SECRET_FIELDS = new Set(["fcmToken"]);

export const user_data_export_v1 = onCall(async (request) => {
  requireAppCheckWhenEnforced(request);
  const uid = requireVerifiedUser(request);
  const firestore = admin.firestore();
  const database = admin.database();
  const userRef = firestore.collection("users").doc(uid);
  const list = (name: string) => userRef.collection(name).limit(LIST_LIMIT).get();

  const [
    userDoc,
    publicProfile,
    friends,
    incoming,
    outgoing,
    blocked,
    invites,
    rtdbUser,
    sentTransfers,
  ] = await Promise.all([
    userRef.get(),
    userRef.collection("public").doc("profile").get(),
    list("friends"),
    list("incomingRequests"),
    list("outgoingRequests"),
    list("blockedUsers"),
    list("inviteRecords"),
    database.ref(`users/${uid}`).get(),
    database.ref(`transfers/${uid}`).get(),
  ]);

  const user = userDoc.data() ?? {};
  const realtime = (rtdbUser.val() ?? {}) as Record<string, any>;
  const rows = (snapshot: FirebaseFirestore.QuerySnapshot) =>
    snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));

  return {
    version: 2,
    generatedAt: new Date().toISOString(),
    user,
    handle: typeof user.handleNormalized === "string" ? user.handleNormalized : null,
    publicProfile: publicProfile.data() ?? null,
    friends: rows(friends),
    incomingRequests: rows(incoming),
    outgoingRequests: rows(outgoing),
    blockedUsers: rows(blocked),
    inviteRecords: rows(invites),
    devices: exportDevices(realtime.devices),
    transferRequests: entries(realtime.transfer_requests),
    sentTransfers: entries(sentTransfers.val()),
  };
});

function entries(value: unknown): Array<Record<string, unknown>> {
  if (!value || typeof value !== "object") return [];
  return Object.entries(value as Record<string, unknown>)
    .slice(0, LIST_LIMIT)
    .map(([id, data]) => ({
      id,
      ...(data && typeof data === "object" ? (data as Record<string, unknown>) : {}),
    }));
}

function exportDevices(value: unknown): Array<Record<string, unknown>> {
  return entries(value).map((device) => {
    const copy: Record<string, unknown> = { ...device };
    const privateFields = copy.private;
    if (privateFields && typeof privateFields === "object") {
      const cleaned: Record<string, unknown> = {};
      for (const [key, field] of Object.entries(privateFields)) {
        if (DEVICE_SECRET_FIELDS.has(key)) {
          cleaned[`has${key[0].toUpperCase()}${key.slice(1)}`] = field != null;
        } else {
          cleaned[key] = field;
        }
      }
      copy.private = cleaned;
    }
    return copy;
  });
}
