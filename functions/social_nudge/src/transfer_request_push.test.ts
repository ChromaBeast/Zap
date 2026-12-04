import {
  addDevice,
  addFriendEdge,
  mockGetUser,
  mockSendEachForMulticast,
  resetHarness,
} from "./test_harness";

const CreateTransferRequest = require("./index").CreateTransferRequest.handler;
const asAlice = { auth: { uid: "alice", token: { name: "Alice" } } };

describe("CreateTransferRequest push", () => {
  beforeEach(() => {
    resetHarness();
    mockGetUser.mockResolvedValue({ uid: "alice", displayName: "Alice" });
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 2,
      failureCount: 0,
      responses: [{ success: true }, { success: true }],
    });
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
  });

  test("notifies all of a friend's devices as part of the request", async () => {
    addDevice("bob", "laptop", { token: "token-laptop" });
    addDevice("bob", "phone", { token: "token-phone" });

    const result = await CreateTransferRequest(
      { recipientUid: "bob", senderDeviceId: "sender", fileName: "a.txt", fileSize: 3 },
      asAlice,
    );

    expect(mockSendEachForMulticast).toHaveBeenCalledTimes(1);
    const message = mockSendEachForMulticast.mock.calls[0][0];
    expect(message.tokens.sort()).toEqual(["token-laptop", "token-phone"]);
    expect(message.data).toMatchObject({
      type: "transfer_request",
      senderId: "alice",
      recipientUid: "bob",
      requestId: result.requestId,
      filename: "a.txt",
    });
    expect(message.data.recipientDeviceId).toBeUndefined();
    expect(result).toMatchObject({ notified: true, noRecipientTokens: false });
  });

  test("still creates the request when the recipient has no tokens", async () => {
    addDevice("bob", "laptop");

    const result = await CreateTransferRequest(
      { recipientUid: "bob", fileName: "a.txt", fileSize: 3 },
      asAlice,
    );

    expect(result.requestId).toBeTruthy();
    expect(mockSendEachForMulticast).not.toHaveBeenCalled();
    expect(result).toMatchObject({ notified: false, noRecipientTokens: true });
  });

  test("a push failure does not fail the request", async () => {
    addDevice("bob", "laptop", { token: "token-laptop" });
    mockSendEachForMulticast.mockRejectedValue(new Error("fcm down"));

    const result = await CreateTransferRequest(
      { recipientUid: "bob", fileName: "a.txt", fileSize: 3 },
      asAlice,
    );

    expect(result.requestId).toBeTruthy();
    expect(result.notified).toBe(false);
  });
});

describe("warm-up pings", () => {
  const index = require("./index");

  test.each(["CreateTransferRequest", "CreateTransferSession"])(
    "%s returns early without auth or side effects",
    async (name) => {
      resetHarness();
      const result = await index[name].handler({ warmup: true }, {});
      expect(result).toEqual({ warmed: true });
      expect(mockSendEachForMulticast).not.toHaveBeenCalled();
    },
  );

  test("SocialNudge warms only for a signed-in caller", async () => {
    resetHarness();
    await expect(
      index.SocialNudge.handler({ warmup: true }, {}),
    ).rejects.toMatchObject({ code: "unauthenticated" });
    const result = await index.SocialNudge.handler(
      { warmup: true },
      { auth: { uid: "alice", token: {} } },
    );
    expect(result).toEqual({ warmed: true });
    expect(mockSendEachForMulticast).not.toHaveBeenCalled();
  });
});

describe("transferRequestAlert", () => {
  const { transferRequestAlert } = require("./transfer_request_push");

  test("names the sender in the title and the file in the body", () => {
    expect(transferRequestAlert("Alice", "a.txt")).toEqual({
      title: "Alice wants to send you a file",
      body: "a.txt",
    });
  });

  test("falls back to a neutral title without a sender name", () => {
    expect(transferRequestAlert("  ", "a.txt").title).toBe(
      "Incoming file request"
    );
  });
});
