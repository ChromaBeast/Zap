import {
  addFriendEdge,
  getRtdbValue,
  mockGetUser,
  mockSendEachForMulticast,
  resetHarness,
  setRtdbValue,
} from "./test_harness";

const CreateTransferRequest = require("./index").CreateTransferRequest.handler;
const RespondTransferRequest = require("./index").RespondTransferRequest.handler;
const asAlice = { auth: { uid: "alice", token: { name: "Alice" } } };

describe("CreateTransferRequest field limits", () => {
  beforeEach(() => {
    resetHarness();
    mockGetUser.mockResolvedValue({ uid: "alice", displayName: "Alice" });
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 0,
      failureCount: 0,
      responses: [],
    });
    addFriendEdge("alice", "bob");
  });

  const send = (data: Record<string, unknown>, auth: unknown = asAlice) =>
    CreateTransferRequest({ recipientUid: "bob", ...data }, auth);

  test("accepts a 255 character file name", async () => {
    await expect(
      send({ fileName: "a".repeat(255), fileSize: 1 })
    ).resolves.toMatchObject({ requestId: expect.any(String) });
  });

  test("rejects a 256 character file name", async () => {
    await expect(
      send({ fileName: "a".repeat(256), fileSize: 1 })
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("rejects an oversized name inside the files list", async () => {
    await expect(
      send({ files: [{ fileName: "a".repeat(256), fileSize: 1 }] })
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("rejects an oversized relative path and sha256", async () => {
    await expect(
      send({
        files: [{ fileName: "a", fileSize: 1, relativePath: "p".repeat(2049) }],
      })
    ).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(
      send({ files: [{ fileName: "a", fileSize: 1, sha256: "h".repeat(129) }] })
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("rejects a non-string file name", async () => {
    await expect(
      send({ files: [{ fileName: 5, fileSize: 1 }] })
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("rejects an oversized sender transfer id", async () => {
    await expect(
      send({ fileName: "a", fileSize: 1, senderTransferId: "t".repeat(257) })
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("stores only the known file fields", async () => {
    const result = await send({
      files: [{ fileName: "a.txt", fileSize: 2, sha256: "abc", evil: "x" }],
    });
    const stored = getRtdbValue(`users/bob/transfer_requests/${result.requestId}`);
    expect(stored.files).toEqual([{ fileName: "a.txt", fileSize: 2, sha256: "abc" }]);
  });

  test("truncates a long sender name", async () => {
    const result = await send(
      { fileName: "a", fileSize: 1 },
      { auth: { uid: "alice", token: { name: "N".repeat(400) } } }
    );
    const stored = getRtdbValue(`users/bob/transfer_requests/${result.requestId}`);
    expect(stored.senderName).toHaveLength(255);
  });
});

describe("transfer request volume", () => {
  const bob = { auth: { uid: "bob", token: {} } };
  const send = () =>
    CreateTransferRequest(
      { recipientUid: "bob", fileName: "a", fileSize: 1 },
      asAlice
    );
  const seedPending = (count: number, timestamp: number, senderId = "alice") => {
    for (let i = 0; i < count; i += 1) {
      setRtdbValue(`users/bob/transfer_requests/${senderId}${timestamp}_${i}`, {
        senderId, status: "pending", timestamp,
      });
    }
  };

  beforeEach(() => {
    resetHarness();
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 0, failureCount: 0, responses: [],
    });
    addFriendEdge("alice", "bob");
  });

  test("stops at 30 unanswered requests from one sender", async () => {
    seedPending(30, Date.now() - 1000);
    await expect(send()).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("ignores other senders and requests older than a day", async () => {
    seedPending(30, Date.now() - 1000, "carol");
    seedPending(30, Date.now() - 25 * 60 * 60 * 1000);
    await expect(send()).resolves.toMatchObject({ requestId: expect.any(String) });
  });

  test("caps a sender at 300 a day", async () => {
    setRtdbValue("callable_rate/alice/transfer_request_create/day", {
      windowStart: Date.now() - 1000, count: 300,
    });
    await expect(send()).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("a repeated answer succeeds without another audit row", async () => {
    const { requestId } = await send();
    const accept = () =>
      RespondTransferRequest(
        { requestId, action: "accepted", acceptedDeviceId: "laptop" },
        bob
      );
    await accept();
    await accept();
    const events = Object.values<any>(
      getRtdbValue(`transfer_request_audit/bob/${requestId}`)
    ).map((row) => row.event);
    expect(events).toEqual(["created", "accepted"]);
  });

  test("rejects ids that are paths and overlong selections", async () => {
    const { requestId } = await send();
    await expect(RespondTransferRequest(
      { requestId: `${requestId}/files`, action: "rejected" }, bob
    )).rejects.toMatchObject({ code: "invalid-argument" });
    await expect(RespondTransferRequest(
      { requestId, action: "accepted", acceptedDeviceId: "laptop",
        acceptedSenderTransferIds: Array(51).fill("t") }, bob
    )).rejects.toMatchObject({ code: "invalid-argument" });
  });
});
