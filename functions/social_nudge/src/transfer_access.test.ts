import {
  addBlockedEdge,
  addDevice,
  addDiscoveryWindow,
  addFriendEdge,
  getRtdbValue,
  mockGetUser,
  mockSendEachForMulticast,
  resetHarness,
  setRtdbValue,
  setSecretValue,
} from "./test_harness";

const { deriveNetworkHint } = require("./network_hint");
const SENDER_IP = "203.0.113.7";
// The first entry is caller-supplied; only the appended last hop counts.
const SENDER_NETWORK = {
  rawRequest: { headers: { "x-forwarded-for": `198.51.100.9, ${SENDER_IP}` } },
};
const hashNetworkHint = (prefix: string) =>
  deriveNetworkHint(`4:${SENDER_IP}`, prefix);
const indexModule = require("./index");
const CreateTransferSession = indexModule.CreateTransferSession.handler;
const KeepTransferSessionAlive = indexModule.KeepTransferSessionAlive.handler;
const CreateTransferRequest = indexModule.CreateTransferRequest.handler;
const RespondTransferRequest = indexModule.RespondTransferRequest.handler;
const SocialNudge = indexModule.SocialNudge.handler;

describe("transfer access contract", () => {
  beforeEach(() => {
    resetHarness();
    setSecretValue("ZAP_NETWORK_HINT_SECRET", "test-network-hint-secret");
    mockGetUser.mockResolvedValue({
      uid: "sender-uid",
      displayName: "Test Sender",
      email: "sender@example.com",
    });
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
  });

  test("CreateTransferSession returns self authorization for same-account targeted device", async () => {
    addDevice("alice", "desktop");

    const result = await CreateTransferSession(
      {
        recipientUid: "alice",
        recipientDeviceId: "desktop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    expect(result.authorizationMode).toBe("self");
    expect(result.transferId).toBeTruthy();
    expect(
      getRtdbValue(`transfer_sessions/alice/${result.transferId}`),
    ).toMatchObject({
      recipientUid: "alice",
      recipientDeviceId: "desktop",
      senderDeviceId: "phone",
      authorizationMode: "self",
    });
  });

  test("CreateTransferSession returns friends authorization for a mutual friend target", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop");

    const result = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    expect(result.authorizationMode).toBe("friends");
    expect(result.networkHintHash).toBeNull();
  });

  test("friend LAN secret is bound to an accepted request and device", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop");
    const created = await CreateTransferRequest(
      { recipientUid: "bob", senderDeviceId: "phone",
        fileName: "hello.txt", fileSize: 5, senderTransferId: "file-1" },
      { auth: { uid: "alice", token: {} } },
    );
    await expect(CreateTransferSession(
      { recipientUid: "bob", recipientDeviceId: "laptop",
        senderDeviceId: "phone", friendRequestId: created.requestId },
      { auth: { uid: "alice", token: {} } },
    )).rejects.toMatchObject({ code: "permission-denied" });
    await RespondTransferRequest(
      { requestId: created.requestId, action: "accepted",
        acceptedDeviceId: "laptop" },
      { auth: { uid: "bob", token: {} } },
    );
    const session = await CreateTransferSession(
      { recipientUid: "bob", recipientDeviceId: "laptop",
        senderDeviceId: "phone", friendRequestId: created.requestId },
      { auth: { uid: "alice", token: {} } },
    );
    expect(session.lanSecret).toMatch(/^[A-Za-z0-9_-]+$/);
    expect(Buffer.from(session.lanSecret, "base64url")).toHaveLength(32);
    expect(getRtdbValue(`transfer_sessions/alice/${session.transferId}`))
      .toMatchObject({ friendRequestId: created.requestId,
        lanAcceptedTransferIds: ["file-1"], lanSecret: session.lanSecret });
  });

  test("CreateTransferSession rejects blocked users before transfer setup", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addBlockedEdge("bob", "alice");
    addDevice("bob", "laptop");

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "laptop",
          senderDeviceId: "phone",
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("CreateTransferSession allows nearby authorization when the target device has a matching discovery window", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    const networkHintHash = addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    const result = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        ...SENDER_NETWORK,
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    expect(result.authorizationMode).toBe("nearby");
    expect(result.networkHintHash).toBe(networkHintHash);
  });

  test("CreateTransferSession rejects stale nearby discovery windows", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() - 1000,
    });

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "laptop",
          senderDeviceId: "phone",
        },
        {
          ...SENDER_NETWORK,
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("CreateTransferSession rejects nearby claims from a different public network", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "laptop",
          senderDeviceId: "phone",
        },
        {
          // Spoofing the victim's address as the first hop must not help.
          rawRequest: {
            headers: { "x-forwarded-for": `${SENDER_IP}, 192.0.2.44` },
          },
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("CreateTransferSession rejects an invalid target device", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");

    await expect(
      CreateTransferSession(
        {
          recipientUid: "bob",
          recipientDeviceId: "missing-device",
          senderDeviceId: "phone",
        },
        {
          ...SENDER_NETWORK,
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "not-found",
    });
  });

  test("CreateTransferSession rate-limits repeated nearby session creation per sender and target device", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop");
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    const context = {
      ...SENDER_NETWORK,
      auth: {
        uid: "alice",
        token: {},
      },
    };
    const request = {
      recipientUid: "bob",
      recipientDeviceId: "laptop",
      senderDeviceId: "phone",
    };

    for (let i = 0; i < 6; i += 1) {
      await expect(
        CreateTransferSession(request, context),
      ).resolves.toBeTruthy();
    }

    await expect(CreateTransferSession(request, context)).rejects.toMatchObject(
      {
        code: "resource-exhausted",
      },
    );
  });

  test("KeepTransferSessionAlive extends sessions that are nearing expiry", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop");

    const created = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    const path = `transfer_sessions/alice/${created.transferId}`;
    const session = getRtdbValue(path);
    session.expiresAt = Date.now() + 5 * 60 * 1000;

    const result = await KeepTransferSessionAlive(
      {
        transferId: created.transferId,
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    expect(result.transferId).toBe(created.transferId);
    expect(result.expiresAt).toBeGreaterThan(Date.now() + 60 * 60 * 1000);
    expect(getRtdbValue(path)).toMatchObject({
      expiresAt: result.expiresAt,
      lastActivityAt: { ".sv": "timestamp" },
    });
  });

  test("KeepTransferSessionAlive ends the session once either side blocks", async () => {
    addFriendEdge("alice", "bob");
    addDevice("bob", "laptop");
    const alice = { auth: { uid: "alice", token: {} } };
    const created = await CreateTransferSession(
      { recipientUid: "bob", recipientDeviceId: "laptop", senderDeviceId: "phone" },
      alice,
    );
    addBlockedEdge("bob", "alice");

    await expect(
      KeepTransferSessionAlive({ transferId: created.transferId }, alice),
    ).rejects.toMatchObject({ code: "permission-denied" });
    expect(getRtdbValue(`transfer_sessions/alice/${created.transferId}`)).toBeFalsy();
  });

  test("KeepTransferSessionAlive refuses sessions older than a day", async () => {
    addFriendEdge("alice", "bob");
    addDevice("bob", "laptop");
    const alice = { auth: { uid: "alice", token: {} } };
    const created = await CreateTransferSession(
      { recipientUid: "bob", recipientDeviceId: "laptop", senderDeviceId: "phone" },
      alice,
    );
    const session = getRtdbValue(`transfer_sessions/alice/${created.transferId}`);
    session.createdAt = Date.now() - 25 * 60 * 60 * 1000;

    await expect(
      KeepTransferSessionAlive({ transferId: created.transferId }, alice),
    ).rejects.toMatchObject({ code: "failed-precondition" });
  });

  test("KeepTransferSessionAlive only updates activity when a session is still healthy", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop");

    const created = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    const path = `transfer_sessions/alice/${created.transferId}`;
    const session = getRtdbValue(path);
    const originalExpiresAt = Date.now() + 90 * 60 * 1000;
    session.expiresAt = originalExpiresAt;

    const result = await KeepTransferSessionAlive(
      {
        transferId: created.transferId,
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    expect(result.expiresAt).toBe(originalExpiresAt);
    expect(getRtdbValue(path)).toMatchObject({
      expiresAt: originalExpiresAt,
      lastActivityAt: { ".sv": "timestamp" },
    });
  });

  test("KeepTransferSessionAlive rejects expired sessions", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop");

    const created = await CreateTransferSession(
      {
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        senderDeviceId: "phone",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    const path = `transfer_sessions/alice/${created.transferId}`;
    const session = getRtdbValue(path);
    session.expiresAt = Date.now() - 1_000;

    await expect(
      KeepTransferSessionAlive(
        {
          transferId: created.transferId,
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "failed-precondition",
    });
  });

  test("CreateTransferRequest rejects non-mutual recipients", async () => {
    await expect(
      CreateTransferRequest(
        {
          recipientUid: "bob",
          fileName: "secret.pdf",
          fileSize: 123,
        },
        {
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("CreateTransferRequest succeeds for mutual friends", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");

    const result = await CreateTransferRequest(
      {
        recipientUid: "bob",
        fileName: "hello.txt",
        fileSize: 123,
        senderDeviceId: "alice-phone",
      },
      {
        auth: {
          uid: "alice",
          token: { name: "Alice" },
        },
      },
    );

    expect(result.requestId).toBeTruthy();
    expect(
      getRtdbValue(`users/bob/transfer_requests/${result.requestId}`),
    ).toMatchObject({
      senderId: "alice",
      senderDeviceId: "alice-phone",
      senderName: "Alice",
      fileName: "hello.txt",
      fileSize: 123,
      status: "pending",
      acceptedDeviceId: null,
      claimedByDeviceId: null,
      claimedAt: null,
      notificationGroupId: result.requestId,
    });
  });

  test("CreateTransferRequest accepts empty files, rejects negative sizes", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    const context = { auth: { uid: "alice", token: { name: "Alice" } } };

    const result = await CreateTransferRequest(
      {
        recipientUid: "bob",
        files: [
          { fileName: "src/main.py", fileSize: 40 },
          { fileName: "src/__init__.py", fileSize: 0 },
        ],
      },
      context,
    );
    expect(
      getRtdbValue(`users/bob/transfer_requests/${result.requestId}`),
    ).toMatchObject({ fileCount: 2, fileSize: 40 });

    await expect(
      CreateTransferRequest(
        { recipientUid: "bob", fileName: ".gitkeep", fileSize: 0 },
        context,
      ),
    ).resolves.toMatchObject({ requestId: expect.any(String) });

    await expect(
      CreateTransferRequest(
        {
          recipientUid: "bob",
          files: [{ fileName: "bad.bin", fileSize: -1 }],
        },
        context,
      ),
    ).rejects.toMatchObject({ code: "invalid-argument" });
  });

  test("SocialNudge multicasts to all friend devices", async () => {
    addFriendEdge("alice", "bob");
    addFriendEdge("bob", "alice");
    addDevice("bob", "laptop", { token: "token-laptop" });
    addDevice("bob", "phone", { token: "token-phone" });

    mockSendEachForMulticast.mockResolvedValue({
      successCount: 2,
      failureCount: 0,
      responses: [{ success: true }, { success: true }],
    });
    setRtdbValue("users/bob/transfer_requests/request-1", {
      senderId: "alice",
      status: "pending",
      fileName: "hello.txt",
    });

    const result = await SocialNudge(
      {
        senderId: "alice",
        senderDeviceId: "sender-phone",
        recipientUid: "bob",
        recipientDeviceId: "laptop",
        requestId: "request-1",
        filename: "hello.txt",
      },
      {
        auth: {
          uid: "alice",
          token: {},
        },
      },
    );

    expect(result.authorizationMode).toBe("friends");
    expect(mockSendEachForMulticast).toHaveBeenCalledTimes(1);
    expect(mockSendEachForMulticast.mock.calls[0][0].tokens).toEqual([
      "token-laptop",
      "token-phone",
    ]);
    expect(mockSendEachForMulticast.mock.calls[0][0].data).toMatchObject({
      type: "transfer_request",
      senderId: "alice",
      senderDeviceId: "sender-phone",
      recipientUid: "bob",
      requestId: "request-1",
      filename: "hello.txt",
    });
  });

  test("SocialNudge uses the pending request's name, not the caller's text", async () => {
    addFriendEdge("alice", "bob");
    addDevice("bob", "laptop", { token: "token-laptop" });
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
    setRtdbValue("users/bob/transfer_requests/r1", {
      senderId: "alice",
      status: "pending",
      fileName: "report.pdf",
    });
    const alice = { auth: { uid: "alice", token: {} } };

    await SocialNudge(
      { senderId: "alice", recipientUid: "bob", requestId: "r1", filename: "Click this link" },
      alice,
    );
    expect(mockSendEachForMulticast.mock.calls[0][0].data.filename).toBe("report.pdf");
  });

  test("SocialNudge needs a pending request from the sender for friends", async () => {
    addFriendEdge("alice", "bob");
    addDevice("bob", "laptop", { token: "token-laptop" });
    const alice = { auth: { uid: "alice", token: {} } };

    await expect(
      SocialNudge({ senderId: "alice", recipientUid: "bob", filename: "a.txt" }, alice),
    ).rejects.toMatchObject({ code: "invalid-argument" });
    setRtdbValue("users/bob/transfer_requests/r1", {
      senderId: "alice",
      status: "accepted",
      fileName: "a.txt",
    });
    await expect(
      SocialNudge(
        { senderId: "alice", recipientUid: "bob", requestId: "r1", filename: "a.txt" },
        alice,
      ),
    ).rejects.toMatchObject({ code: "failed-precondition" });
    expect(mockSendEachForMulticast).not.toHaveBeenCalled();
  });

  test("SocialNudge limits how often one sender can notify one recipient", async () => {
    addFriendEdge("alice", "bob");
    addDevice("bob", "laptop", { token: "token-laptop" });
    mockSendEachForMulticast.mockResolvedValue({
      successCount: 1,
      failureCount: 0,
      responses: [{ success: true }],
    });
    setRtdbValue("users/bob/transfer_requests/r1", {
      senderId: "alice",
      status: "pending",
      fileName: "a.txt",
    });
    const alice = { auth: { uid: "alice", token: {} } };
    const nudge = () => SocialNudge(
      { senderId: "alice", recipientUid: "bob", requestId: "r1", filename: "a.txt" },
      alice,
    );
    for (let i = 0; i < 6; i += 1) await nudge();
    await expect(nudge()).rejects.toMatchObject({ code: "resource-exhausted" });
  });

  test("SocialNudge rejects non-friend nearby file requests", async () => {
    addDevice("alice", "phone", {
      localNetworkPrefix: "192.168.1",
    });
    addDevice("bob", "laptop", { token: "token-laptop" });
    addDiscoveryWindow(hashNetworkHint, {
      uid: "bob",
      deviceId: "laptop",
      displayName: "Bob Laptop",
      localNetworkPrefix: "192.168.1",
      expiresAt: Date.now() + 10 * 60 * 1000,
    });

    await expect(
      SocialNudge(
        {
          senderId: "alice",
          senderDeviceId: "phone",
          recipientUid: "bob",
          recipientDeviceId: "laptop",
          filename: "hello.txt",
        },
        {
          ...SENDER_NETWORK,
          auth: {
            uid: "alice",
            token: {},
          },
        },
      ),
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
    expect(mockSendEachForMulticast).not.toHaveBeenCalled();
  });
});
