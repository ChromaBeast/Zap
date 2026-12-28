import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";

import { childKeys, childPages } from "./database_walk";
import {
  MAX_SESSION_LIFETIME_MS,
  PENDING_REQUEST_TTL_MS,
} from "./transfer_session_cleanup";

const HOUR_MS = 60 * 60 * 1000;

/** Signaling messages are read within seconds; older ones are litter. */
export const SIGNALING_MESSAGE_TTL_MS = HOUR_MS;
/** Progress rows are only useful while a transfer runs. */
export const TRANSFER_PROGRESS_TTL_MS = 24 * HOUR_MS;
/** Longer than the longest rate window (a day), so no live counter goes. */
export const RATE_COUNTER_TTL_MS = 25 * HOUR_MS;
/** How long the created/accepted/rejected trail of a request is kept. */
export const REQUEST_AUDIT_TTL_MS = 30 * 24 * HOUR_MS;

/**
 * Rows per query under client-written nodes. The rules cap a signaling
 * message near 350 kB, so a page stays below 20 MB.
 */
const ROW_PAGE = 50;
/** Leaves the rest of a flooded node to the next run, so others get a turn. */
const MAX_ROW_PAGES = 100;
/** Accounts per read in trees that only the functions write, in small rows. */
const ACCOUNT_PAGE = 100;

export interface SweepResult {
  sessions: number;
  signaling: number;
  transfers: number;
  requests: number;
  audit: number;
  counters: number;
  discovery: number;
  /** Trees whose sweep threw; the others still ran. */
  failed: string[];
}

type Query = admin.database.Query;
type Tree = Record<string, unknown>;

function children(value: unknown): Array<[string, unknown]> {
  return value && typeof value === "object"
    ? Object.entries(value as Tree)
    : [];
}

function numberAt(value: unknown, key: string): number | null {
  const raw = value && typeof value === "object"
    ? (value as Tree)[key]
    : undefined;
  return typeof raw === "number" ? raw : null;
}

/** Deletes [keys], which may be relative paths, under [path] in one write. */
async function removeUnder(path: string, keys: string[]): Promise<number> {
  if (keys.length > 0) {
    await admin
      .database()
      .ref(path)
      .update(Object.fromEntries(keys.map((key) => [key, null])));
  }
  return keys.length;
}

/** Deletes every direct child of [path] that a query finds, page by page. */
async function removeMatching(
  path: string,
  queries: ReadonlyArray<(ref: admin.database.Reference) => Query>
): Promise<number> {
  const ref = admin.database().ref(path);
  let removed = 0;
  for (const query of queries) {
    for (let page = 0; page < MAX_ROW_PAGES; page += 1) {
      const snapshot = await query(ref).limitToFirst(ROW_PAGE).get();
      const count = await removeUnder(path, Object.keys(snapshot.val() ?? {}));
      removed += count;
      if (count < ROW_PAGE) break;
    }
  }
  return removed;
}

/**
 * Rows whose [field] is older than [ttlMs], missing (it sorts first), or so
 * far ahead of the clock (or no number at all, which sorts last) that it
 * would never get old.
 */
function staleBy(field: string, ttlMs: number, now: number) {
  return [
    (ref: Query) => ref.orderByChild(field).endAt(now - ttlMs),
    (ref: Query) => ref.orderByChild(field).startAt(now + ttlMs),
  ];
}

async function sweepSessions(now: number): Promise<number> {
  let removed = 0;
  for await (const [sender, byId] of childPages("transfer_sessions", ACCOUNT_PAGE)) {
    const expired = children(byId).filter(([, session]) => {
      const expiresAt = numberAt(session, "expiresAt");
      const createdAt = numberAt(session, "createdAt");
      return (
        expiresAt === null ||
        expiresAt <= now ||
        (createdAt !== null && now - createdAt > MAX_SESSION_LIFETIME_MS)
      );
    });
    removed += await removeUnder(
      `transfer_sessions/${sender}`,
      expired.map(([id]) => id)
    );
  }
  return removed;
}

async function sweepSignaling(now: number): Promise<number> {
  let removed = 0;
  for await (const uid of childKeys("signaling")) {
    for await (const device of childKeys(`signaling/${uid}`)) {
      removed += await removeMatching(
        `signaling/${uid}/${device}`,
        staleBy("ts", SIGNALING_MESSAGE_TTL_MS, now)
      );
    }
  }
  return removed;
}

async function sweepTransfers(now: number): Promise<number> {
  let removed = 0;
  for await (const sender of childKeys("transfers")) {
    removed += await removeMatching(
      `transfers/${sender}`,
      staleBy("updatedAt", TRANSFER_PROGRESS_TTL_MS, now)
    );
  }
  return removed;
}

/**
 * Finished requests past their expiry and unanswered ones past their age.
 * Every request leaves an audit row under its recipient, so that tree says
 * whose inboxes to look at.
 */
async function sweepRequestsAndAudit(
  now: number
): Promise<{ requests: number; audit: number }> {
  let requests = 0;
  let audit = 0;
  for await (const [uid, byRequest] of childPages("transfer_request_audit", ACCOUNT_PAGE)) {
    requests += await removeMatching(`users/${uid}/transfer_requests`, [
      (ref) => ref.orderByChild("expiresAt").startAt(1).endAt(now),
      ...staleBy("timestamp", PENDING_REQUEST_TTL_MS, now),
    ]);
    const old = children(byRequest).filter(([, events]) =>
      children(events).every(
        ([, event]) =>
          now - (numberAt(event, "timestamp") ?? 0) > REQUEST_AUDIT_TTL_MS
      )
    );
    audit += await removeUnder(
      `transfer_request_audit/${uid}`,
      old.map(([id]) => id)
    );
  }
  return { requests, audit };
}

/** Counter nodes: how many keys lie between the root and `windowStart`. */
const COUNTER_ROOTS: ReadonlyArray<readonly [string, number]> = [
  ["callable_rate", 3],
  ["transfer_request_rate", 2],
  ["turn_credentials_rate", 1],
  ["people_lookup_rate", 1],
  ["handle_availability_rate", 1],
];

/** Relative paths of the counters [depth] levels below that have run out. */
function expiredCounters(value: unknown, depth: number, now: number): string[] {
  if (depth === 0) {
    const start = numberAt(value, "windowStart") ?? 0;
    return now - start > RATE_COUNTER_TTL_MS ? [""] : [];
  }
  return children(value).flatMap(([key, child]) =>
    expiredCounters(child, depth - 1, now).map((rest) =>
      rest ? `${key}/${rest}` : key
    )
  );
}

async function sweepCounters(now: number): Promise<number> {
  let removed = 0;
  for (const [root, depth] of COUNTER_ROOTS) {
    let batch: string[] = [];
    for await (const [key, value] of childPages(root, ACCOUNT_PAGE)) {
      batch.push(
        ...expiredCounters(value, depth - 1, now).map((rest) =>
          rest ? `${key}/${rest}` : key
        )
      );
      if (batch.length >= 500) {
        removed += await removeUnder(root, batch);
        batch = [];
      }
    }
    removed += await removeUnder(root, batch);
  }
  return removed;
}

async function sweepDiscovery(now: number): Promise<number> {
  let removed = 0;
  for await (const [hash, byUid] of childPages("discovery", ACCOUNT_PAGE)) {
    const expired = children(byUid).flatMap(([uid, byDevice]) =>
      children(byDevice)
        .filter(([, entry]) => (numberAt(entry, "expiresAt") ?? 0) <= now)
        .map(([device]) => `${uid}/${device}`)
    );
    removed += await removeUnder(`discovery/${hash}`, expired);
  }
  return removed;
}

/**
 * Deletes expired transfer sessions, requests, signaling messages, progress
 * rows and rate counters, so nothing keeps granting access or piling up after
 * a transfer ends. Each tree is read in pages and swept on its own, so one
 * oversized or broken tree does not stop the rest.
 */
export async function sweepExpiredTransferData(
  now: number = Date.now()
): Promise<SweepResult> {
  const failed: string[] = [];
  const run = async <T>(name: string, fallback: T, sweep: () => Promise<T>) => {
    try {
      return await sweep();
    } catch (error) {
      logger.error("transfer_sweep_failed", { name, error: String(error) });
      failed.push(name);
      return fallback;
    }
  };
  // Sessions first: they are the only ones that still grant access.
  const sessions = await run("sessions", 0, () => sweepSessions(now));
  const { requests, audit } = await run(
    "requests",
    { requests: 0, audit: 0 },
    () => sweepRequestsAndAudit(now)
  );
  const counters = await run("counters", 0, () => sweepCounters(now));
  const discovery = await run("discovery", 0, () => sweepDiscovery(now));
  const signaling = await run("signaling", 0, () => sweepSignaling(now));
  const transfers = await run("transfers", 0, () => sweepTransfers(now));
  return {
    sessions,
    signaling,
    transfers,
    requests,
    audit,
    counters,
    discovery,
    failed,
  };
}
