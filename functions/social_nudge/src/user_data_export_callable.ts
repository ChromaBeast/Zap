import * as admin from "firebase-admin";
import { onCall } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import { DATA_EXPORT_WINDOWS, enforceCallableRateLimit } from "./callable_rate_limit";

const LIST_LIMIT = 500;

/** The rows of a node with the newest [timeField], never the whole node. */
async function readRows(path: string, timeField: string): Promise<unknown> {
  const rows = await admin
    .database()
    .ref(path)
    .orderByChild(timeField)
    .limitToLast(LIST_LIMIT)
    .get();
  return rows.val();
}

/** Device fields that are delivery addresses, not the user's own data. */
const DEVICE_SECRET_FIELDS = new Set(["fcmToken"]);

export const user_data_export_v1 = onCall(async (request) => {
  requireAppCheckWhenEnforced(request);
  const uid = requireVerifiedUser(request);
  await enforceCallableRateLimit({
    uid,
    bucket: "data_export",
    windows: DATA_EXPORT_WINDOWS,
  });
  const firestore = admin.firestore();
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
    devices,
    transferRequests,
    sentTransfers,
  ] = await Promise.all([
    userRef.get(),
    userRef.collection("public").doc("profile").get(),
    list("friends"),
    list("incomingRequests"),
    list("outgoingRequests"),
    list("blockedUsers"),
    list("inviteRecords"),
    readRows(`users/${uid}/devices`, "lastSeen"),
    readRows(`users/${uid}/transfer_requests`, "timestamp"),
    readRows(`transfers/${uid}`, "updatedAt"),
  ]);

  const user = userDoc.data() ?? {};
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
    devices: exportDevices(devices),
    transferRequests: entries(transferRequests),
    sentTransfers: entries(sentTransfers),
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
