import * as admin from "firebase-admin";

/** No session, however often kept alive, outlives this. */
export const MAX_SESSION_LIFETIME_MS = 24 * 60 * 60 * 1000;

/**
 * Removes every transfer session either user opened to the other, so a block
 * or unfriend also ends the signaling access those sessions grant.
 */
export async function endTransferSessionsBetween(
  a: string,
  b: string
): Promise<number> {
  const db = admin.database();
  let removed = 0;
  for (const [senderUid, recipientUid] of [
    [a, b],
    [b, a],
  ]) {
    const snapshot = await db.ref(`transfer_sessions/${senderUid}`).get();
    const sessions = (snapshot.val() ?? {}) as Record<
      string,
      { recipientUid?: unknown } | null
    >;
    for (const [transferId, session] of Object.entries(sessions)) {
      if (session?.recipientUid !== recipientUid) continue;
      await db.ref(`transfer_sessions/${senderUid}/${transferId}`).remove();
      removed += 1;
    }
  }
  return removed;
}

/** Signaling messages are read within seconds; older ones are litter. */
export const SIGNALING_MESSAGE_TTL_MS = 60 * 60 * 1000;
/** Progress rows are only useful while a transfer runs. */
export const TRANSFER_PROGRESS_TTL_MS = 24 * 60 * 60 * 1000;

export interface SweepResult {
  sessions: number;
  signaling: number;
  transfers: number;
  discovery: number;
}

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

async function removeAll(paths: string[]): Promise<void> {
  const db = admin.database();
  for (let i = 0; i < paths.length; i += 50) {
    await Promise.all(
      paths.slice(i, i + 50).map((path) => db.ref(path).remove())
    );
  }
}

/**
 * Deletes expired transfer sessions, stale signaling messages, old progress
 * rows and expired discovery entries, so nothing keeps granting access or
 * piling up after a transfer ends.
 */
export async function sweepExpiredTransferData(
  now: number = Date.now()
): Promise<SweepResult> {
  const db = admin.database();
  const read = async (path: string) => (await db.ref(path).get()).val();
  const sessions: string[] = [];
  for (const [sender, byId] of children(await read("transfer_sessions"))) {
    for (const [id, session] of children(byId)) {
      const expiresAt = numberAt(session, "expiresAt");
      const createdAt = numberAt(session, "createdAt");
      if (expiresAt === null || expiresAt <= now ||
          (createdAt !== null && now - createdAt > MAX_SESSION_LIFETIME_MS)) {
        sessions.push(`transfer_sessions/${sender}/${id}`);
      }
    }
  }
  const signaling: string[] = [];
  for (const [uid, byDevice] of children(await read("signaling"))) {
    for (const [device, messages] of children(byDevice)) {
      for (const [id, message] of children(messages)) {
        const ts = numberAt(message, "ts");
        if (ts === null || now - ts > SIGNALING_MESSAGE_TTL_MS) {
          signaling.push(`signaling/${uid}/${device}/${id}`);
        }
      }
    }
  }
  const transfers: string[] = [];
  for (const [sender, byId] of children(await read("transfers"))) {
    for (const [id, row] of children(byId)) {
      const updatedAt = numberAt(row, "updatedAt") ?? numberAt(row, "startedAt");
      if (updatedAt === null || now - updatedAt > TRANSFER_PROGRESS_TTL_MS) {
        transfers.push(`transfers/${sender}/${id}`);
      }
    }
  }
  const discovery: string[] = [];
  for (const [hash, byUid] of children(await read("discovery"))) {
    for (const [uid, byDevice] of children(byUid)) {
      for (const [device, entry] of children(byDevice)) {
        const expiresAt = numberAt(entry, "expiresAt");
        if (expiresAt === null || expiresAt <= now) {
          discovery.push(`discovery/${hash}/${uid}/${device}`);
        }
      }
    }
  }
  await removeAll([...sessions, ...signaling, ...transfers, ...discovery]);
  return {
    sessions: sessions.length,
    signaling: signaling.length,
    transfers: transfers.length,
    discovery: discovery.length,
  };
}
