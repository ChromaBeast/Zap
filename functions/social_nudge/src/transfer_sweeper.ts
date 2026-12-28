import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";

import { childBatches, childKeys, childPages } from "./database_walk";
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
/** How long the trail of a request or a nearby attempt is kept. */
export const REQUEST_AUDIT_TTL_MS = 30 * 24 * HOUR_MS;

/**
 * Rows per query under client-written nodes. The rules cap a signaling
 * message near 350 kB, so a page stays below 20 MB.
 */
const ROW_PAGE = 50;
/** Leaves the rest of a flooded node to the next run, so others get a turn. */
const MAX_ROW_PAGES = 100;
/** Requests or events per read in the audit trees, a few short rows each. */
const AUDIT_PAGE = 200;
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

type IsStale = (row: unknown) => boolean;

/**
 * Deletes the rows that are stale, each in a transaction that looks again:
 * a row read a moment ago may have been renewed or answered since.
 */
async function removeIfStale(
  path: string,
  rows: Array<[string, unknown]>,
  isStale: IsStale
): Promise<number> {
  const removed = await Promise.all(
    rows
      .filter(([, row]) => isStale(row))
      .map(async ([key]) => {
        let deletes = false;
        const result = await admin
          .database()
          .ref(`${path}/${key}`)
          .transaction((current: unknown) => {
            deletes = current !== null && isStale(current);
            return current === null || deletes ? null : undefined;
          });
        return result.committed && deletes;
      })
  );
  return removed.filter(Boolean).length;
}

interface FieldRange {
  field: string;
  from?: number;
  to?: number;
}

/**
 * Hands every direct child of [path] in one of [ranges] to [remove], page by
 * page. [remove] may leave rows in place: the next page starts after them.
 */
async function sweepRanges(
  path: string,
  ranges: readonly FieldRange[],
  remove: (rows: Array<[string, unknown]>) => Promise<number>
): Promise<number> {
  let removed = 0;
  for (const { field, from, to } of ranges) {
    const ordered = admin.database().ref(path).orderByChild(field);
    let query: Query = from === undefined ? ordered : ordered.startAt(from);
    for (let page = 0; page < MAX_ROW_PAGES; page += 1) {
      const bounded = to === undefined ? query : query.endAt(to);
      const snapshot = await bounded.limitToFirst(ROW_PAGE).get();
      const rows: Array<[string, unknown]> = [];
      snapshot.forEach((child) => {
        if (child.key !== null) rows.push([child.key, child.val()]);
      });
      removed += await remove(rows);
      if (rows.length < ROW_PAGE) break;
      const [lastKey, lastRow] = rows[rows.length - 1];
      const value = (lastRow as Tree | null)?.[field] ?? null;
      // The rules allow only numbers here; an object cannot be a cursor.
      if (typeof value === "object" && value !== null) break;
      query = ordered.startAfter(value as string | number | boolean | null, lastKey);
    }
  }
  return removed;
}

/**
 * Rows whose [field] is older than [ttlMs], missing (it sorts first), or so
 * far ahead of the clock (or no number at all, which sorts last) that it
 * would never get old.
 */
function staleRanges(field: string, ttlMs: number, now: number): FieldRange[] {
  return [
    { field, to: now - ttlMs },
    { field, from: now + ttlMs },
  ];
}

/** The same test on a time already read; null when the row has none. */
function isStaleTime(time: number | null, ttlMs: number, now: number): boolean {
  return time === null || Math.abs(now - time) >= ttlMs;
}

async function sweepSessions(now: number): Promise<number> {
  const isStale: IsStale = (session) => {
    const expiresAt = numberAt(session, "expiresAt");
    const createdAt = numberAt(session, "createdAt");
    return (
      expiresAt === null ||
      expiresAt <= now ||
      (createdAt !== null && now - createdAt > MAX_SESSION_LIFETIME_MS)
    );
  };
  let removed = 0;
  for await (const sender of childKeys("transfer_sessions")) {
    const path = `transfer_sessions/${sender}`;
    for await (const rows of childBatches(path, ROW_PAGE)) {
      removed += await removeIfStale(path, rows, isStale);
    }
  }
  return removed;
}

async function sweepSignaling(now: number): Promise<number> {
  let removed = 0;
  for await (const uid of childKeys("signaling")) {
    for await (const device of childKeys(`signaling/${uid}`)) {
      const path = `signaling/${uid}/${device}`;
      removed += await sweepRanges(
        path,
        staleRanges("ts", SIGNALING_MESSAGE_TTL_MS, now),
        // The rules let nobody change a message, so none can become fresh.
        (rows) => removeUnder(path, rows.map(([id]) => id))
      );
    }
  }
  return removed;
}

async function sweepTransfers(now: number): Promise<number> {
  const isStale: IsStale = (row) =>
    isStaleTime(
      numberAt(row, "updatedAt") ?? numberAt(row, "startedAt"),
      TRANSFER_PROGRESS_TTL_MS,
      now
    );
  let removed = 0;
  for await (const sender of childKeys("transfers")) {
    const path = `transfers/${sender}`;
    removed += await sweepRanges(
      path,
      staleRanges("updatedAt", TRANSFER_PROGRESS_TTL_MS, now),
      (rows) => removeIfStale(path, rows, isStale)
    );
  }
  return removed;
}

/**
 * Finished requests past their expiry and unanswered ones past their age.
 * Every request is written together with an audit row under its recipient, so
 * that tree says whose inboxes to look at.
 */
async function sweepRequestsAndAudit(
  now: number
): Promise<{ requests: number; audit: number }> {
  const isStale: IsStale = (row) => {
    // An answer sets the expiry. One too far ahead was not set by the app.
    const expiresAt = numberAt(row, "expiresAt");
    return expiresAt !== null && expiresAt < now + PENDING_REQUEST_TTL_MS
      ? expiresAt <= now
      : isStaleTime(numberAt(row, "timestamp"), PENDING_REQUEST_TTL_MS, now);
  };
  const isOldTrail = ([, events]: [string, unknown]) =>
    children(events).every(
      ([, event]) =>
        now - (numberAt(event, "timestamp") ?? 0) > REQUEST_AUDIT_TTL_MS
    );
  let requests = 0;
  let audit = 0;
  for await (const uid of childKeys("transfer_request_audit")) {
    const inbox = `users/${uid}/transfer_requests`;
    requests += await sweepRanges(
      inbox,
      [
        { field: "expiresAt", from: 1, to: now },
        ...staleRanges("timestamp", PENDING_REQUEST_TTL_MS, now),
      ],
      (rows) => removeIfStale(inbox, rows, isStale)
    );
    const trail = `transfer_request_audit/${uid}`;
    for await (const rows of childBatches(trail, AUDIT_PAGE)) {
      audit += await removeUnder(
        trail,
        rows.filter(isOldTrail).map(([id]) => id)
      );
    }
  }
  return { requests, audit };
}

/** Nearby attempts, oldest first: push ids sort by time. */
async function sweepNearbyAudit(now: number): Promise<number> {
  let removed = 0;
  for await (const uid of childKeys("nearby_audit")) {
    for await (const device of childKeys(`nearby_audit/${uid}`)) {
      const path = `nearby_audit/${uid}/${device}`;
      for await (const rows of childBatches(path, AUDIT_PAGE)) {
        const old = rows.filter(
          ([, event]) =>
            now - (numberAt(event, "timestamp") ?? 0) > REQUEST_AUDIT_TTL_MS
        );
        removed += await removeUnder(path, old.map(([id]) => id));
        if (old.length < rows.length) break;
      }
    }
  }
  return removed;
}

/** Counter nodes: how many keys lie between the root and `windowStart`. */
const COUNTER_ROOTS: ReadonlyArray<readonly [string, number]> = [
  ["callable_rate", 3],
  ["transfer_request_rate", 2],
  ["turn_credentials_rate", 1],
  ["people_lookup_rate", 1],
  ["handle_availability_rate", 1],
  ["nearby_rate/session", 3],
  ["nearby_rate/nudge", 3],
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
  const nearbyAudit = await run("nearby_audit", 0, () => sweepNearbyAudit(now));
  const counters = await run("counters", 0, () => sweepCounters(now));
  const discovery = await run("discovery", 0, () => sweepDiscovery(now));
  const signaling = await run("signaling", 0, () => sweepSignaling(now));
  const transfers = await run("transfers", 0, () => sweepTransfers(now));
  return {
    sessions,
    signaling,
    transfers,
    requests,
    audit: audit + nearbyAudit,
    counters,
    discovery,
    failed,
  };
}
