import * as admin from "firebase-admin";
import { logger } from "firebase-functions/v2";

import { isFunctionsEmulator } from "./emulator";

const REQUEST_TIMEOUT_MS = 60_000;

/**
 * Yields the keys directly under [path] without downloading what is below
 * them. Clients write those trees, so one account can make its part larger
 * than this function's memory.
 *
 * The key list itself comes in one answer: `shallow` cannot be combined with
 * a limit, and at some 30 bytes a key a million accounts still fit in memory.
 *
 * Only the REST API can list keys alone. If that call fails, this walks the
 * tree one child at a time, which still keeps a single child in memory.
 */
export async function* childKeys(path: string): AsyncGenerator<string> {
  let keys: string[] | null = null;
  // The emulator takes neither this address nor these credentials.
  if (!isFunctionsEmulator()) {
    try {
      keys = await listKeysOverRest(path);
    } catch (error) {
      logger.warn("database_shallow_read_failed", {
        path,
        error: String(error),
      });
    }
  }
  if (keys) {
    yield* keys;
  } else {
    for await (const [key] of childPages(path, 1)) yield key;
  }
}

/** Every child of [path] in key order, read [pageSize] at a time. */
export async function* childPages(
  path: string,
  pageSize: number
): AsyncGenerator<[string, unknown]> {
  for await (const page of childBatches(path, pageSize)) yield* page;
}

/** Like [childPages], but yields each page whole. */
export async function* childBatches(
  path: string,
  pageSize: number
): AsyncGenerator<Array<[string, unknown]>> {
  const ordered = admin.database().ref(path).orderByKey();
  let last: string | null = null;
  for (;;) {
    const query: admin.database.Query = last === null ? ordered : ordered.startAfter(last);
    const snapshot = await query.limitToFirst(pageSize).get();
    // forEach keeps key order, which the keys of val() do not.
    const page: Array<[string, unknown]> = [];
    snapshot.forEach((child) => {
      if (child.key !== null) page.push([child.key, child.val()]);
    });
    if (page.length === 0) return;
    yield page;
    last = page[page.length - 1][0];
  }
}

async function listKeysOverRest(path: string): Promise<string[]> {
  const credential = admin.app().options.credential;
  if (!credential) throw new Error("no credential");
  const { access_token: token } = await credential.getAccessToken();
  const response = await fetch(
    `${admin.database().ref(path).toString()}.json?shallow=true`,
    {
      headers: { Authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
    }
  );
  if (!response.ok) throw new Error(`status ${response.status}`);
  const body: unknown = await response.json();
  return body && typeof body === "object" ? Object.keys(body) : [];
}
