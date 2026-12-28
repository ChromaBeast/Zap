import { isIPv4, isIPv6 } from "net";

export interface RawRequestLike {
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

/** `4:<address>` or `6:<first four hextets>`; null when it is no address. */
export function normalizeNetworkScope(address: string): string | null {
  let candidate = address.trim().toLowerCase();
  if (candidate.startsWith("[") && candidate.includes("]")) {
    candidate = candidate.slice(1, candidate.indexOf("]"));
  }
  if (isIPv4(candidate)) return `4:${candidate}`;
  const withoutZone = candidate.split("%")[0];
  if (!isIPv6(withoutZone)) return null;
  const hextets = ipv6Hextets(withoutZone);
  // An IPv4 address in IPv6 form, in any of its spellings.
  if (hextets.slice(0, 6).join(":") === "0:0:0:0:0:ffff") {
    const octets = hextets.slice(6).flatMap((group) => {
      const value = parseInt(group, 16);
      return [value >> 8, value & 0xff];
    });
    return `4:${octets.join(".")}`;
  }
  return `6:${hextets.slice(0, 4).join(":")}`;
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
