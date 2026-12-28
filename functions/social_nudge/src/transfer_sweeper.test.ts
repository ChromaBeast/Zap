import {
  getRtdbValue,
  interceptRef,
  mockAdminApp,
  resetHarness,
  setRtdbValue,
} from "./test_harness";
import { endTransferSessionsBetween } from "./transfer_session_cleanup";
import { sweepExpiredTransferData } from "./transfer_sweeper";

const now = 1_800_000_000_000;
const hour = 60 * 60 * 1000;

const realFetch = global.fetch;

/** The admin app and a REST answer that lists only the keys under a path. */
function keysOnly(keys: Record<string, string[]>): any {
  mockAdminApp.mockReturnValue({
    options: {
      credential: { getAccessToken: async () => ({ access_token: "token" }) },
    },
  });
  return jest.fn(async (url: string) => {
    const path = url.replace("https://db.test/", "").split(".json")[0];
    const names = keys[path] ?? [];
    return {
      ok: true,
      json: async () => Object.fromEntries(names.map((name) => [name, true])),
    };
  });
}

afterEach(() => {
  global.fetch = realFetch;
});

describe("sweepExpiredTransferData", () => {
  beforeEach(() => resetHarness());

  test("removes expired and over-age sessions but keeps live ones", async () => {
    setRtdbValue("transfer_sessions/alice/live", {
      recipientUid: "bob", createdAt: now - hour, expiresAt: now + hour,
    });
    setRtdbValue("transfer_sessions/alice/expired", {
      recipientUid: "bob", createdAt: now - 2 * hour, expiresAt: now - 1,
    });
    setRtdbValue("transfer_sessions/alice/ancient", {
      recipientUid: "bob", createdAt: now - 25 * hour, expiresAt: now + hour,
    });

    const result = await sweepExpiredTransferData(now);

    expect(result.sessions).toBe(2);
    expect(getRtdbValue("transfer_sessions/alice/live")).not.toBeNull();
    expect(getRtdbValue("transfer_sessions/alice/expired")).toBeFalsy();
    expect(getRtdbValue("transfer_sessions/alice/ancient")).toBeFalsy();
  });

  test("removes stale signaling, progress rows and discovery entries", async () => {
    setRtdbValue("signaling/bob/dev1/old", { ts: now - 2 * hour });
    setRtdbValue("signaling/bob/dev1/new", { ts: now - 1000 });
    setRtdbValue("transfers/alice/old", { updatedAt: now - 30 * hour });
    setRtdbValue("transfers/alice/new", { updatedAt: now - hour });
    setRtdbValue("discovery/hash/alice/dev1", { expiresAt: now - 1 });
    setRtdbValue("discovery/hash/bob/dev2", { expiresAt: now + 1000 });

    const result = await sweepExpiredTransferData(now);

    expect(result).toMatchObject({
      sessions: 0, signaling: 1, transfers: 1, discovery: 1, failed: [],
    });
    expect(getRtdbValue("signaling/bob/dev1/old")).toBeFalsy();
    expect(getRtdbValue("signaling/bob/dev1/new")).not.toBeNull();
    expect(getRtdbValue("transfers/alice/old")).toBeFalsy();
    expect(getRtdbValue("transfers/alice/new")).not.toBeNull();
    expect(getRtdbValue("discovery/hash/alice/dev1")).toBeFalsy();
    expect(getRtdbValue("discovery/hash/bob/dev2")).not.toBeNull();
  });
});

describe("sweeping rows clients can shape", () => {
  beforeEach(() => resetHarness());

  test("removes rows dated far ahead or without a usable date", async () => {
    setRtdbValue("signaling/bob/dev1", {
      future: { ts: now + 1000 * hour },
      text: { ts: "x" },
      none: { type: "offer" },
      skewed: { ts: now + 60_000 },
    });
    setRtdbValue("transfers/alice", {
      future: { updatedAt: now + 1000 * hour },
      none: { recipientUid: "bob" },
      live: { updatedAt: now },
    });

    await sweepExpiredTransferData(now);

    expect(Object.keys(getRtdbValue("signaling/bob/dev1"))).toEqual(["skewed"]);
    expect(Object.keys(getRtdbValue("transfers/alice"))).toEqual(["live"]);
  });

  test("works through more rows than fit on one page", async () => {
    for (let i = 0; i < 230; i += 1) {
      setRtdbValue(`transfers/alice/old${i}`, { updatedAt: now - 30 * hour });
    }
    setRtdbValue("transfers/bob/old", { updatedAt: now - 30 * hour });
    expect((await sweepExpiredTransferData(now)).transfers).toBe(231);
  });
});

describe("rows that change or pile up during a sweep", () => {
  beforeEach(() => resetHarness());

  /** Runs [change] between the sweeper's query and its delete of [path]. */
  function beforeDelete(path: string, change: () => void): void {
    interceptRef((ref) => {
      if (ref.path !== path) return ref;
      const transaction = ref.transaction.bind(ref);
      ref.transaction = async (update: any) => {
        change();
        return transaction(update);
      };
      return ref;
    });
  }

  test("keeps a session that was renewed after it was read", async () => {
    const path = "transfer_sessions/alice/s1";
    setRtdbValue(path, { createdAt: now - hour, expiresAt: now - 1 });
    beforeDelete(path, () => setRtdbValue(`${path}/expiresAt`, now + hour));
    expect((await sweepExpiredTransferData(now)).sessions).toBe(0);
    expect(getRtdbValue(path).expiresAt).toBe(now + hour);
  });

  test("keeps a request that was answered after it was read", async () => {
    const path = "users/bob/transfer_requests/r1";
    setRtdbValue("transfer_request_audit/bob/r1/e1", { timestamp: now });
    setRtdbValue(path, { status: "pending", timestamp: now - 25 * hour });
    beforeDelete(path, () =>
      setRtdbValue(path, {
        status: "accepted", timestamp: now - 25 * hour, expiresAt: now + hour,
      })
    );
    expect((await sweepExpiredTransferData(now)).requests).toBe(0);
    expect(getRtdbValue(path).status).toBe("accepted");
  });

  test("a row without updatedAt ages by startedAt", async () => {
    for (let i = 0; i < 60; i += 1) {
      setRtdbValue(`transfers/alice/live${i}`, { startedAt: now - hour });
    }
    // Sorts after the live rows, on the second page.
    setRtdbValue("transfers/alice/old", { startedAt: now - 30 * hour });
    expect((await sweepExpiredTransferData(now)).transfers).toBe(1);
    expect(getRtdbValue("transfers/alice/old")).toBeFalsy();
    expect(Object.keys(getRtdbValue("transfers/alice"))).toHaveLength(60);
  });

  test("never reads all of an account's sessions or audit rows at once", async () => {
    const day = 24 * hour;
    for (let i = 0; i < 450; i += 1) {
      setRtdbValue(`transfer_sessions/alice/s${i}`, { expiresAt: 1 });
      setRtdbValue(`transfer_request_audit/bob/r${i}/e`, { timestamp: now - 40 * day });
      setRtdbValue(`nearby_audit/bob/dev/n${i}`, { timestamp: now - 40 * day });
    }
    setRtdbValue("nearby_audit/bob/dev/p1", { timestamp: now - day });
    global.fetch = keysOnly({
      transfer_sessions: ["alice"],
      transfer_request_audit: ["bob"],
      nearby_audit: ["bob"],
      "nearby_audit/bob": ["dev"],
    });
    const whole: string[] = [];
    interceptRef((ref) => {
      ref.get = async () => {
        whole.push(ref.path);
        throw new Error("read whole");
      };
      return ref;
    });
    expect(await sweepExpiredTransferData(now))
      .toMatchObject({ sessions: 450, audit: 900, failed: [] });
    expect(whole).toEqual([]);
    expect(Object.keys(getRtdbValue("nearby_audit/bob/dev"))).toEqual(["p1"]);
  });
});

describe("sweeping requests, audit rows and counters", () => {
  beforeEach(() => resetHarness());

  test("removes finished and unanswered requests past their time", async () => {
    setRtdbValue("transfer_request_audit/bob/r1/e1", { timestamp: now });
    setRtdbValue("users/bob/transfer_requests", {
      finished: { status: "accepted", timestamp: now - hour, expiresAt: now - 1 },
      unanswered: { status: "pending", timestamp: now - 25 * hour },
      accepted: { status: "accepted", timestamp: now - hour, expiresAt: now + 1 },
      waiting: { status: "pending", timestamp: now - hour },
    });
    const result = await sweepExpiredTransferData(now);
    expect(result.requests).toBe(2);
    expect(Object.keys(getRtdbValue("users/bob/transfer_requests")))
      .toEqual(["accepted", "waiting"]);
  });

  test("ages out the audit trail after 30 days", async () => {
    const day = 24 * hour;
    setRtdbValue("transfer_request_audit/bob", {
      old: { a: { timestamp: now - 40 * day }, b: { timestamp: now - 31 * day } },
      mixed: { a: { timestamp: now - 40 * day }, b: { timestamp: now - day } },
    });
    expect((await sweepExpiredTransferData(now)).audit).toBe(1);
    expect(Object.keys(getRtdbValue("transfer_request_audit/bob"))).toEqual(["mixed"]);
  });

  test("removes only counters whose longest window has passed", async () => {
    const old = { windowStart: now - 26 * hour, count: 1 };
    const live = { windowStart: now - 23 * hour, count: 1 };
    setRtdbValue("callable_rate/alice/claim_handle", { minute: old, day: live });
    setRtdbValue("transfer_request_rate/alice", { bob: old, carol: live });
    setRtdbValue("handle_availability_rate", { a: old, b: live });
    setRtdbValue("people_lookup_rate", { a: old });
    setRtdbValue("turn_credentials_rate", { alice: old });
    setRtdbValue("nearby_rate/session/alice/bob", { dev1: old, dev2: live });
    setRtdbValue("nearby_rate/nudge/alice/bob", { dev1: old });

    expect((await sweepExpiredTransferData(now)).counters).toBe(7);
    expect(getRtdbValue("nearby_rate/session/alice/bob")).toEqual({ dev2: live });
    expect(getRtdbValue("callable_rate/alice/claim_handle")).toEqual({ day: live });
    expect(getRtdbValue("transfer_request_rate/alice")).toEqual({ carol: live });
    expect(getRtdbValue("handle_availability_rate")).toEqual({ b: live });
  });
});

describe("reading keys without the rows below them", () => {
  beforeEach(() => {
    resetHarness();
    mockAdminApp.mockReturnValue({
      options: {
        credential: { getAccessToken: async () => ({ access_token: "token" }) },
      },
    });
  });

  test("asks the REST API for the keys only", async () => {
    setRtdbValue("transfers/alice/old", { updatedAt: now - 30 * hour });
    const fetchMock = jest.fn(async (url: string) => ({
      ok: true,
      json: async () => (url.includes("/transfers.json") ? { alice: true } : null),
    }));
    global.fetch = fetchMock as any;

    expect((await sweepExpiredTransferData(now)).transfers).toBe(1);
    expect(fetchMock).toHaveBeenCalledWith(
      "https://db.test/transfers.json?shallow=true",
      expect.objectContaining({ headers: { Authorization: "Bearer token" } })
    );
  });

  test("falls back to one account at a time when that fails", async () => {
    setRtdbValue("transfers/alice/old", { updatedAt: now - 30 * hour });
    setRtdbValue("transfers/bob/old", { updatedAt: now - 30 * hour });
    global.fetch = jest.fn(async () => ({ ok: false, status: 500 })) as any;
    expect(await sweepExpiredTransferData(now))
      .toMatchObject({ transfers: 2, failed: [] });
  });

  test("a tree that cannot be read does not stop the others", async () => {
    setRtdbValue("transfers/alice/old", { updatedAt: now - 30 * hour });
    global.fetch = jest.fn(async (url: string) => ({
      ok: true,
      json: async () => {
        if (url.includes("/signaling.json")) return { bob: true };
        if (url.includes("/signaling/bob.json")) return { dev: true };
        return url.includes("/transfers.json") ? { alice: true } : null;
      },
    })) as any;
    interceptRef((ref) => {
      if (ref.path === "signaling/bob/dev") throw new Error("too large");
      return ref;
    });
    const result = await sweepExpiredTransferData(now);
    expect(result).toMatchObject({ transfers: 1, failed: ["signaling"] });
  });
});

describe("endTransferSessionsBetween", () => {
  beforeEach(() => resetHarness());

  test("ends sessions in both directions and leaves other people's alone", async () => {
    setRtdbValue("transfer_sessions/alice/t1", { recipientUid: "bob" });
    setRtdbValue("transfer_sessions/bob/t2", { recipientUid: "alice" });
    setRtdbValue("transfer_sessions/alice/t3", { recipientUid: "carol" });

    expect(await endTransferSessionsBetween("alice", "bob")).toBe(2);
    expect(getRtdbValue("transfer_sessions/alice/t1")).toBeFalsy();
    expect(getRtdbValue("transfer_sessions/bob/t2")).toBeFalsy();
    expect(getRtdbValue("transfer_sessions/alice/t3")).not.toBeNull();
  });
});
