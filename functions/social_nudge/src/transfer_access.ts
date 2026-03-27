import { createHash } from "crypto";

import * as admin from "firebase-admin";
import * as functions from "firebase-functions/v1";

import { areMutualFriends, assertNotBlockedEitherWay } from "./friend_access";

export const TransferAuthorizationMode = {
  self: "self",
  friends: "friends",
  nearby: "nearby",
} as const;

export type TransferAuthorizationMode =
  (typeof TransferAuthorizationMode)[keyof typeof TransferAuthorizationMode];

export interface TransferAuthorizationResult {
  authorizationMode: TransferAuthorizationMode;
  networkHintHash?: string;
}

interface ResolveTransferAuthorizationOptions {
  senderId: string;
  recipientUid: string;
  recipientDeviceId?: string;
  senderDeviceId?: string;
  requireRecipientDevice?: boolean;
}

export async function resolveTransferAuthorization(
  options: ResolveTransferAuthorizationOptions
): Promise<TransferAuthorizationResult> {
  const {
    senderId,
    recipientUid,
    recipientDeviceId,
    senderDeviceId,
    requireRecipientDevice = false,
  } = options;

  const normalizedRecipientDeviceId = recipientDeviceId?.trim();
  const normalizedSenderDeviceId = senderDeviceId?.trim();
  if (requireRecipientDevice && !normalizedRecipientDeviceId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "recipientDeviceId is required"
    );
  }

  const db = admin.database();
  await assertNotBlockedEitherWay(
    senderId,
    recipientUid,
    "You cannot contact this user"
  );
  if (senderId === recipientUid) {
    if (normalizedRecipientDeviceId) {
      await assertDeviceExists(db, recipientUid, normalizedRecipientDeviceId);
    }
    return {
      authorizationMode: TransferAuthorizationMode.self,
    };
  }

  if (await areMutualFriends(senderId, recipientUid)) {
    if (normalizedRecipientDeviceId) {
      await assertDeviceExists(db, recipientUid, normalizedRecipientDeviceId);
    }
    return {
      authorizationMode: TransferAuthorizationMode.friends,
    };
  }

  if (!normalizedRecipientDeviceId) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "You can only contact non-friends through Nearby on this network"
    );
  }

  if (!normalizedSenderDeviceId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "senderDeviceId is required for nearby transfers"
    );
  }

  await assertDeviceExists(db, recipientUid, normalizedRecipientDeviceId);
  const networkHintHash = await resolveSenderNetworkHintHash(
    db,
    senderId,
    normalizedSenderDeviceId
  );
  await assertActiveDiscoveryWindow(
    db,
    networkHintHash,
    recipientUid,
    normalizedRecipientDeviceId
  );

  return {
    authorizationMode: TransferAuthorizationMode.nearby,
    networkHintHash,
  };
}

export function hashNetworkHint(localNetworkPrefix: string): string {
  return createHash("sha256").update(localNetworkPrefix).digest("hex");
}

async function resolveSenderNetworkHintHash(
  db: admin.database.Database,
  senderId: string,
  senderDeviceId: string
): Promise<string> {
  const senderDeviceSnap = await db
    .ref(`users/${senderId}/devices/${senderDeviceId}`)
    .get();
  if (!senderDeviceSnap.exists()) {
    throw new functions.https.HttpsError(
      "not-found",
      "Sender device is not registered"
    );
  }

  const localNetworkPrefix = senderDeviceSnap
    .child("private")
    .child("localNetworkPrefix")
    .val() as string | null;
  if (!localNetworkPrefix || !localNetworkPrefix.trim()) {
    throw new functions.https.HttpsError(
      "failed-precondition",
      "Nearby transfers require a local network connection"
    );
  }

  return hashNetworkHint(localNetworkPrefix.trim());
}

async function assertDeviceExists(
  db: admin.database.Database,
  uid: string,
  deviceId: string
): Promise<void> {
  const deviceSnap = await db.ref(`users/${uid}/devices/${deviceId}`).get();
  if (!deviceSnap.exists()) {
    throw new functions.https.HttpsError(
      "not-found",
      "Target device is not registered"
    );
  }
}

async function assertActiveDiscoveryWindow(
  db: admin.database.Database,
  networkHintHash: string,
  recipientUid: string,
  recipientDeviceId: string
): Promise<void> {
  const discoverySnap = await db
    .ref(`discovery/${networkHintHash}/${recipientUid}/${recipientDeviceId}`)
    .get();
  if (!discoverySnap.exists()) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "This device is not currently open to nearby transfers"
    );
  }

  const expiresAt = discoverySnap.child("expiresAt").val() as number | null;
  const deviceId = discoverySnap.child("deviceId").val() as string | null;
  const uid = discoverySnap.child("uid").val() as string | null;
  const entryNetworkHintHash =
    discoverySnap.child("networkHintHash").val() as string | null;
  if (
    !expiresAt ||
    expiresAt <= Date.now() ||
    !deviceId ||
    deviceId !== recipientDeviceId ||
    !uid ||
    uid !== recipientUid ||
    !entryNetworkHintHash ||
    entryNetworkHintHash !== networkHintHash
  ) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "This device is not currently open to nearby transfers"
    );
  }
}
