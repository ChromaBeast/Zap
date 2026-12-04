import * as admin from "firebase-admin";
import {
  onCall,
  HttpsError,
  type CallableRequest,
} from "firebase-functions/v2/https";

import { requireAppCheckWhenEnforced, requireVerifiedUser } from "./auth_guard";
import {
  NETWORK_HINT_SECRET,
  clientNetworkScope,
  deriveNetworkHint,
  normalizeLocalNetworkPrefix,
} from "./network_hint";

interface NetworkHintRequest {
  deviceId?: string;
}

/**
 * Returns the discovery bucket for the caller's current network. The prefix
 * is read from the same device record that nearby authorization reads, so the
 * hint a recipient publishes under is the one a sender is checked against.
 */
export const GetNetworkHint = onCall(
  { secrets: [NETWORK_HINT_SECRET] },
  async (request: CallableRequest<NetworkHintRequest>) => {
    requireAppCheckWhenEnforced(request);
    const uid = requireVerifiedUser(request);
    const deviceId = request.data?.deviceId?.trim();
    if (!deviceId) {
      throw new HttpsError("invalid-argument", "deviceId is required");
    }

    const prefixSnap = await admin
      .database()
      .ref(`users/${uid}/devices/${deviceId}/private/localNetworkPrefix`)
      .get();
    const localNetworkPrefix = normalizeLocalNetworkPrefix(prefixSnap.val());
    const publicScope = clientNetworkScope(request.rawRequest);
    if (!localNetworkPrefix || !publicScope) {
      throw new HttpsError(
        "failed-precondition",
        "Nearby discovery requires a local network connection",
      );
    }

    return {
      networkHintHash: deriveNetworkHint(publicScope, localNetworkPrefix),
    };
  },
);
