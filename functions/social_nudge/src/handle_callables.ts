import { createHash } from "crypto";
import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import { enforceCallableRateLimit, HANDLE_CLAIM_WINDOWS } from "./callable_rate_limit";
import {
  requireAppCheckWhenEnforced,
  requireAuthenticatedUser,
} from "./auth_guard";
import { clientNetworkScope } from "./network_scope";

interface HandleRequest {
  handle?: string;
  displayName?: string;
  handleSearchEnabled?: boolean;
}

const HANDLE_PATTERN = /^[a-z0-9_]{3,20}$/;
const AVAILABILITY_LIMIT = 60;
const AVAILABILITY_WINDOW_MS = 60 * 1000;
// A handle claimed by an account that never verifies its email is held for
// this long, then anyone else may take it.
export const UNVERIFIED_HOLD_MS = 7 * 24 * 60 * 60 * 1000;

export const CheckHandleAvailability = onCall(
  async (request: CallableRequest<HandleRequest>) => {
    requireAppCheckWhenEnforced(request);
    const normalizedHandle = normalizeHandle(request.data.handle);
    await enforceAvailabilityLimit(request);

    const reservation = await admin
      .firestore()
      .collection("handles")
      .doc(normalizedHandle)
      .get();
    const owner = reservation.data()?.uid;
    const releasable =
      reservation.exists &&
      owner !== request.auth?.uid &&
      (await isReleasableReservation(reservation.data()));
    return {
      available:
        !reservation.exists || owner === request.auth?.uid || releasable,
      handle: normalizedHandle,
      normalizedHandle,
    };
  }
);

export const ClaimHandle = onCall(
  async (request: CallableRequest<HandleRequest>) => {
    requireAppCheckWhenEnforced(request);
    const uid = requireAuthenticatedUser(request);
    const normalizedHandle = normalizeHandle(request.data.handle);
    const requestedName = request.data.displayName?.trim();
    if (requestedName != null && requestedName.length > 60) {
      throw new HttpsError(
        "invalid-argument",
        "Display name must be 60 characters or fewer."
      );
    }
    if (
      request.data.handleSearchEnabled != null &&
      typeof request.data.handleSearchEnabled !== "boolean"
    ) {
      throw new HttpsError(
        "invalid-argument",
        "handleSearchEnabled must be a boolean."
      );
    }

    await enforceCallableRateLimit({
      uid,
      bucket: "claim_handle",
      windows: HANDLE_CLAIM_WINDOWS,
    });

    const verified = isVerifiedToken(request);
    const firestore = admin.firestore();
    const existing = await firestore
      .collection("handles")
      .doc(normalizedHandle)
      .get();
    const releaseStale =
      existing.exists &&
      existing.data()?.uid !== uid &&
      (await isReleasableReservation(existing.data()));
    const userRef = firestore.collection("users").doc(uid);
    const publicRef = userRef.collection("public").doc("profile");
    const newReservationRef = firestore
      .collection("handles")
      .doc(normalizedHandle);

    await firestore.runTransaction(async (transaction) => {
      const userSnapshot = await transaction.get(userRef);
      const userData = userSnapshot.data() ?? {};
      const oldHandle =
        typeof userData.handleNormalized === "string"
          ? userData.handleNormalized
          : "";
      const [newReservation, oldReservation] = await Promise.all([
        transaction.get(newReservationRef),
        oldHandle && oldHandle !== normalizedHandle
          ? transaction.get(firestore.collection("handles").doc(oldHandle))
          : Promise.resolve(null),
      ]);

      const reservationOwner = newReservation.data()?.uid;
      const takingStale =
        releaseStale &&
        newReservation.data()?.uid === existing.data()?.uid &&
        newReservation.data()?.claimedAtMs === existing.data()?.claimedAtMs;
      if (newReservation.exists && reservationOwner !== uid && !takingStale) {
        throw new HttpsError(
          "already-exists",
          "That handle is already taken. Choose another one."
        );
      }

      const displayName =
        requestedName ??
        (typeof userData.displayName === "string"
          ? userData.displayName.trim()
          : "");
      if (!displayName) {
        throw new HttpsError(
          "invalid-argument",
          "A display name is required."
        );
      }
      const handleSearchEnabled =
        request.data.handleSearchEnabled ??
        userData.handleSearchEnabled !== false;
      const updatedAt = admin.firestore.FieldValue.serverTimestamp();
      const profile = {
        handle: normalizedHandle,
        handleNormalized: normalizedHandle,
        handleSearchEnabled,
        displayName,
        updatedAt,
      };

      transaction.set(newReservationRef, {
        uid,
        handle: normalizedHandle,
        verified,
        claimedAtMs: verified
          ? Date.now()
          : unverifiedClaimStart(newReservation.data(), uid),
      });
      if (takingStale && typeof reservationOwner === "string") {
        releaseHandleFrom(transaction, firestore, reservationOwner, normalizedHandle);
      }
      if (
        oldHandle &&
        oldHandle !== normalizedHandle &&
        oldReservation?.exists &&
        oldReservation.data()?.uid === uid
      ) {
        transaction.delete(firestore.collection("handles").doc(oldHandle));
      }
      transaction.set(userRef, profile, { merge: true });
      transaction.set(publicRef, profile, { merge: true });
    });

    return {
      ok: true,
      handle: normalizedHandle,
      normalizedHandle,
    };
  }
);

function isVerifiedToken(request: CallableRequest<HandleRequest>): boolean {
  const token = (request.auth?.token ?? {}) as Record<string, any>;
  return (
    token.email_verified === true &&
    token.firebase?.sign_in_provider !== "anonymous"
  );
}

/**
 * Claiming the same handle again must not restart the hold, or an account
 * that never verifies could keep it for good.
 */
function unverifiedClaimStart(
  existing: Record<string, any> | undefined,
  uid: string
): number {
  const sameHold = existing?.uid === uid && existing.verified === false;
  return sameHold && typeof existing.claimedAtMs === "number"
    ? existing.claimedAtMs
    : Date.now();
}

/**
 * A reservation can be taken over only when it was made unverified, the hold
 * has passed, and its owner still has not verified (or no longer exists).
 * Reservations from before this field existed are never released.
 */
async function isReleasableReservation(
  data: Record<string, any> | undefined
): Promise<boolean> {
  if (!data || data.verified !== false) return false;
  const claimedAtMs = typeof data.claimedAtMs === "number" ? data.claimedAtMs : 0;
  if (Date.now() - claimedAtMs < UNVERIFIED_HOLD_MS) return false;
  if (typeof data.uid !== "string" || !data.uid) return true;
  try {
    const owner = await admin.auth().getUser(data.uid);
    return owner.emailVerified !== true;
  } catch (error: any) {
    if (error?.code === "auth/user-not-found") return true;
    throw error;
  }
}

function releaseHandleFrom(
  transaction: FirebaseFirestore.Transaction,
  firestore: FirebaseFirestore.Firestore,
  ownerUid: string,
  handle: string
): void {
  const cleared = { handle: null, handleNormalized: null };
  const ownerRef = firestore.collection("users").doc(ownerUid);
  transaction.set(ownerRef, cleared, { merge: true });
  transaction.set(ownerRef.collection("public").doc("profile"), cleared, {
    merge: true,
  });
  console.info(`Released stale unverified handle ${handle}`);
}

function normalizeHandle(value: string | undefined): string {
  const candidate = (value ?? "").trim().replace(/^@/, "").toLowerCase();
  if (!HANDLE_PATTERN.test(candidate)) {
    throw new HttpsError(
      "invalid-argument",
      "Handle must be 3–20 characters using letters, numbers, or underscores."
    );
  }
  return candidate;
}

async function enforceAvailabilityLimit(
  request: CallableRequest<HandleRequest>
): Promise<void> {
  // The last forwarded hop, with IPv6 grouped by /64: rawRequest.ip can be an
  // address the caller wrote into X-Forwarded-For.
  const ip = clientNetworkScope(request.rawRequest) ?? "unknown";
  const isAnonymous =
    request.auth?.token?.firebase?.sign_in_provider === "anonymous";
  const identity =
    request.auth?.uid && !isAnonymous ? request.auth.uid : `ip:${ip}`;
  const bucket = createHash("sha256").update(identity).digest("hex");
  const ref = admin.database().ref(`handle_availability_rate/${bucket}`);
  const now = Date.now();
  let blocked = false;

  const result = await ref.transaction((current: any) => {
    const windowStart =
      typeof current?.windowStart === "number" ? current.windowStart : 0;
    const count = typeof current?.count === "number" ? current.count : 0;
    if (!windowStart || now - windowStart > AVAILABILITY_WINDOW_MS) {
      return { windowStart: now, count: 1 };
    }
    if (count >= AVAILABILITY_LIMIT) {
      blocked = true;
      return;
    }
    return { windowStart, count: count + 1 };
  });

  if (blocked || !result.committed) {
    throw new HttpsError(
      "resource-exhausted",
      "Too many handle checks. Please wait and try again."
    );
  }
}
