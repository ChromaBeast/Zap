import { createHash } from "crypto";
import * as admin from "firebase-admin";
import { onCall, HttpsError, type CallableRequest } from "firebase-functions/v2/https";

import {
  requireAppCheckWhenEnforced,
  requireAuthenticatedUser,
} from "./auth_guard";

interface HandleRequest {
  handle?: string;
  displayName?: string;
  handleSearchEnabled?: boolean;
}

const HANDLE_PATTERN = /^[a-z0-9_]{3,20}$/;
const AVAILABILITY_LIMIT = 60;
const AVAILABILITY_WINDOW_MS = 60 * 1000;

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
    return {
      available: !reservation.exists || owner === request.auth?.uid,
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

    const firestore = admin.firestore();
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
      if (newReservation.exists && reservationOwner !== uid) {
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

      transaction.set(newReservationRef, { uid, handle: normalizedHandle });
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
  const ip = request.rawRequest.ip?.trim() || "unknown";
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
