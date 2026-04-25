import * as admin from "firebase-admin";
import { onCall } from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";

export const user_data_export_v1 = onCall(async (request) => {
  requireAppCheckWhenEnforced(request);
  const uid = requireVerifiedUser(request);
  const firestore = admin.firestore();

  const [userDoc, friends, incoming, outgoing, blocked] = await Promise.all([
    firestore.collection("users").doc(uid).get(),
    firestore.collection("users").doc(uid).collection("friends").limit(500).get(),
    firestore
      .collection("users")
      .doc(uid)
      .collection("incomingRequests")
      .limit(500)
      .get(),
    firestore
      .collection("users")
      .doc(uid)
      .collection("outgoingRequests")
      .limit(500)
      .get(),
    firestore.collection("users").doc(uid).collection("blockedUsers").limit(500).get(),
  ]);

  return {
    version: 1,
    generatedAt: new Date().toISOString(),
    user: userDoc.data() ?? {},
    friends: friends.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
    incomingRequests: incoming.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
    outgoingRequests: outgoing.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
    blockedUsers: blocked.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
  };
});

