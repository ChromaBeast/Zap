import { createHmac } from "crypto";

import { defineSecret } from "firebase-functions/params";
import { HttpsError } from "firebase-functions/v2/https";

export { clientNetworkScope } from "./network_scope";

export const NETWORK_HINT_SECRET = defineSecret("ZAP_NETWORK_HINT_SECRET");

const LOCAL_NETWORK_PREFIX = /^\d{1,3}\.\d{1,3}\.\d{1,3}$/;

/**
 * Keyed by a server secret and the caller's public address, so a hint cannot
 * be precomputed or claimed from another network, unlike a bare hash of the
 * client-reported LAN prefix.
 */
export function deriveNetworkHint(
  publicScope: string,
  localNetworkPrefix: string,
): string {
  const secret = NETWORK_HINT_SECRET.value();
  if (!secret) {
    throw new HttpsError(
      "failed-precondition",
      "Network hint secret is not configured",
    );
  }
  return createHmac("sha256", secret)
    .update(`${publicScope}|${localNetworkPrefix}`)
    .digest("hex");
}

export function normalizeLocalNetworkPrefix(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return LOCAL_NETWORK_PREFIX.test(trimmed) ? trimmed : null;
}
