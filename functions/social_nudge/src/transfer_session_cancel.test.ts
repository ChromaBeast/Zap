import {
  addDevice,
  addFriendEdge,
  getRtdbValue,
  resetHarness,
} from "./test_harness";

const indexModule = require("./index");
const CreateTransferSession = indexModule.CreateTransferSession.handler;
const CancelTransferSession = indexModule.CancelTransferSession.handler;

const alice = { auth: { uid: "alice", token: {} } };

async function createFriendSession(): Promise<string> {
  addFriendEdge("alice", "bob");
  addFriendEdge("bob", "alice");
  addDevice("bob", "laptop");
  const result = await CreateTransferSession(
    { recipientUid: "bob", recipientDeviceId: "laptop", senderDeviceId: "phone" },
    alice,
  );
  return result.transferId;
}

describe("CancelTransferSession", () => {
  beforeEach(() => {
    resetHarness();
  });

  test("removes the caller's session and its LAN secret", async () => {
    const transferId = await createFriendSession();
    expect(getRtdbValue(`transfer_sessions/alice/${transferId}`)).toBeTruthy();

    const result = await CancelTransferSession({ transferId }, alice);

    expect(result).toEqual({ transferId, cancelled: true });
    expect(getRtdbValue(`transfer_sessions/alice/${transferId}`)).toBeFalsy();
  });

  test("is idempotent for a missing session", async () => {
    const result = await CancelTransferSession({ transferId: "gone" }, alice);
    expect(result).toEqual({ transferId: "gone", cancelled: false });
  });

  test("cannot cancel another sender's session", async () => {
    const transferId = await createFriendSession();

    const result = await CancelTransferSession(
      { transferId },
      { auth: { uid: "mallory", token: {} } },
    );

    expect(result.cancelled).toBe(false);
    expect(getRtdbValue(`transfer_sessions/alice/${transferId}`)).toBeTruthy();
  });

  test("rejects unauthenticated and empty requests", async () => {
    await expect(CancelTransferSession({ transferId: "x" }, {})).rejects
      .toMatchObject({ code: "unauthenticated" });
    await expect(CancelTransferSession({ transferId: " " }, alice)).rejects
      .toMatchObject({ code: "invalid-argument" });
  });
});
