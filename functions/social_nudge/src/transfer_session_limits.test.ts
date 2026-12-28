import {
  addBlockedEdge,
  addDevice,
  addFriendEdge,
  getRtdbValue,
  interceptRef,
  resetHarness,
  setFirestoreValue,
  setRtdbValue,
} from "./test_harness";

const indexModule = require("./index");
const CreateTransferSession = indexModule.CreateTransferSession.handler;
const KeepTransferSessionAlive = indexModule.KeepTransferSessionAlive.handler;

const alice = { auth: { uid: "alice", token: {} } };
const target = {
  recipientUid: "bob",
  recipientDeviceId: "laptop",
  senderDeviceId: "phone",
};
const create = (over: Record<string, unknown> = {}) =>
  CreateTransferSession({ ...target, ...over }, alice);
const requestPath = "users/bob/transfer_requests/r1";
const accepted = (over: Record<string, unknown> = {}) => ({
  senderId: "alice",
  status: "accepted",
  acceptedDeviceId: "laptop",
  senderTransferId: "file-1",
  expiresAt: Date.now() + 60_000,
  ...over,
});

beforeEach(() => {
  resetHarness();
  addFriendEdge("alice", "bob");
  addDevice("bob", "laptop");
});

describe("a session from an accepted request", () => {
  test("works once", async () => {
    setRtdbValue(requestPath, accepted());
    const session = await create({ friendRequestId: "r1" });
    expect(getRtdbValue(requestPath).sessionId).toBe(session.transferId);
    await expect(create({ friendRequestId: "r1" })).rejects.toMatchObject({
      code: "failed-precondition",
    });
    expect(Object.keys(getRtdbValue("transfer_sessions/alice"))).toHaveLength(1);
  });

  test("can be tried again when the session could not be written", async () => {
    setRtdbValue(requestPath, accepted());
    let failures = 1;
    interceptRef((ref) => {
      if (ref.path !== "transfer_sessions/alice") return ref;
      const session = ref.push();
      const set = session.set.bind(session);
      session.set = async (value: unknown) => {
        // The write lands although its answer is lost.
        await set(value);
        if (failures-- > 0) throw new Error("connection lost");
      };
      ref.push = () => session;
      return ref;
    });
    await expect(create({ friendRequestId: "r1" })).rejects.toThrow("connection lost");
    expect(getRtdbValue("transfer_sessions/alice")).toEqual({});
    const session = await create({ friendRequestId: "r1" });
    expect(getRtdbValue(requestPath).sessionId).toBe(session.transferId);
  });

  test("needs an acceptance that has not expired", async () => {
    for (const expiresAt of [Date.now() - 1, null]) {
      setRtdbValue(requestPath, accepted({ expiresAt }));
      await expect(create({ friendRequestId: "r1" })).rejects.toMatchObject({
        code: "failed-precondition",
      });
    }
    expect(getRtdbValue("transfer_sessions/alice")).toBeUndefined();
  });

  test("refuses a missing request and another device's acceptance", async () => {
    await expect(create({ friendRequestId: "r1" })).rejects.toMatchObject({
      code: "permission-denied",
    });
    setRtdbValue(requestPath, accepted({ acceptedDeviceId: "tablet" }));
    await expect(create({ friendRequestId: "r1" })).rejects.toMatchObject({
      code: "permission-denied",
    });
  });
});

describe("session ids and limits", () => {
  test("refuses ids that would name a nested path", async () => {
    for (const over of [
      { transferId: "a/b" },
      { transferId: "x".repeat(257) },
      { transferId: 5 },
      { friendRequestId: "r1/files" },
      { recipientDeviceId: "laptop/private" },
    ]) {
      await expect(create(over)).rejects.toMatchObject({
        code: "invalid-argument",
      });
    }
    await expect(create({ transferId: "own-id_1" })).resolves.toMatchObject({
      transferId: "own-id_1",
    });
  });

  test("limits friend and self sessions too", async () => {
    setRtdbValue("callable_rate/alice/transfer_session_create/minute", {
      windowStart: Date.now(),
      count: 60,
    });
    await expect(create()).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("limits keepalive calls", async () => {
    setRtdbValue("callable_rate/alice/transfer_session_touch/minute", {
      windowStart: Date.now(),
      count: 600,
    });
    await expect(
      KeepTransferSessionAlive({ transferId: "t1" }, alice)
    ).rejects.toMatchObject({ code: "resource-exhausted" });
  });
});

describe("a relationship that ends while the session is created", () => {
  /** Runs [change] at the moment the session record is written. */
  function duringWrite(change: () => void): void {
    interceptRef((ref) => {
      if (ref.path !== "transfer_sessions/alice") return ref;
      const session = ref.push();
      const set = session.set.bind(session);
      session.set = async (value: unknown) => {
        change();
        await set(value);
      };
      ref.push = () => session;
      return ref;
    });
  }

  test.each([
    ["block", () => addBlockedEdge("bob", "alice")],
    ["unfriend", () => setFirestoreValue("users/bob/friends/alice", undefined)],
  ])("%s leaves no session behind", async (_name, change) => {
    duringWrite(change);
    await expect(create()).rejects.toMatchObject({ code: "permission-denied" });
    expect(getRtdbValue("transfer_sessions/alice")).toEqual({});
  });
});
