import { createHmac } from "crypto";
import { isIPv4, isIPv6 } from "net";

import { defineSecret } from "firebase-functions/params";
import { HttpsError } from "firebase-functions/v2/https";

export const NETWORK_HINT_SECRET = defineSecret("ZAP_NETWORK_HINT_SECRET");

const LOCAL_NETWORK_PREFIX = /^\d{1,3}\.\d{1,3}\.\d{1,3}$/;

interface RawRequestLike {
  headers?: Record<string, string | string[] | undefined>;
  ip?: string;
}

/**
 * The public address scope the server saw for this call: the full IPv4
 * address, or the /64 for IPv6 (devices on one LAN share a prefix but not an
 * address). Returns null when no address can be read.
 */
export function clientNetworkScope(rawRequest?: RawRequestLike): string | null {
  const forwarded = rawRequest?.headers?.["x-forwarded-for"];
  const header = Array.isArray(forwarded) ? forwarded.join(",") : forwarded;
  // Google's front end appends the address it saw to whatever the client sent,
  // so only the last hop is trustworthy; earlier entries are caller-supplied.
  const lastHop = header
    ?.split(",")
    .map((entry) => entry.trim())
    .filter(Boolean)
    .pop();
  const address = lastHop ?? rawRequest?.ip;
  return address ? normalizeNetworkScope(address) : null;
}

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

function normalizeNetworkScope(address: string): string | null {
  let candidate = address.trim().toLowerCase();
  if (candidate.startsWith("[") && candidate.includes("]")) {
    candidate = candidate.slice(1, candidate.indexOf("]"));
  }
  const mapped = /^::ffff:(\d+\.\d+\.\d+\.\d+)$/.exec(candidate);
  if (mapped) candidate = mapped[1];
  if (isIPv4(candidate)) return `4:${candidate}`;
  const withoutZone = candidate.split("%")[0];
  if (!isIPv6(withoutZone)) return null;
  return `6:${ipv6Hextets(withoutZone).slice(0, 4).join(":")}`;
}

function ipv6Hextets(address: string): string[] {
  const halves = address.split("::");
  const expand = (part: string | undefined): string[] => {
    if (!part) return [];
    return part.split(":").flatMap((group) => {
      if (!group.includes(".")) return [group];
      const octets = group.split(".").map(Number);
      return [
        ((octets[0] << 8) | octets[1]).toString(16),
        ((octets[2] << 8) | octets[3]).toString(16),
      ];
    });
  };
  const left = expand(halves[0]);
  const right = expand(halves[1]);
  const fill =
    halves.length > 1
      ? new Array(8 - left.length - right.length).fill("0")
      : [];
  return [...left, ...fill, ...right].map((group) =>
    parseInt(group, 16).toString(16),
  );
}
