import {
  addBlockedEdge,
  addFriendEdge,
  addIncomingRequestEdge,
  addOutgoingRequestEdge,
  addUserProfile,
  getFirestoreValue,
  mockGetUser,
  resetHarness,
  setSecretValue,
} from "./test_harness";
import { createPeopleLookupToken } from "./people_lookup_token";
import * as friendRequestSendModule from "./friend_request_send_callable";

const SendFriendRequest = (friendRequestSendModule.SendFriendRequest as any)
  .handler;

describe("send friend request callable", () => {
  beforeEach(() => {
    resetHarness();
    delete process.env.ENFORCE_APP_CHECK;
    delete process.env.FUNCTIONS_ENFORCE_APP_CHECK;
    setSecretValue("ZAP_LOOKUP_TOKEN_SECRET", "test-lookup-secret");
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
    });
  });

  test("rejects unauthenticated calls", async () => {
    await expect(
      SendFriendRequest({ targetUid: "bob" }, {})
    ).rejects.toMatchObject({
      code: "unauthenticated",
    });
  });

  test("rejects unverified users", async () => {
    await expect(
      SendFriendRequest(
        { targetUid: "bob" },
        {
          auth: {
            uid: "alice",
            token: {
              email_verified: false,
              firebase: { sign_in_provider: "password" },
            },
          },
        }
      )
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "Please verify your email address to continue.",
    });
  });

  test("requires app attestation when enforcement is enabled", async () => {
    process.env.FUNCTIONS_ENFORCE_APP_CHECK = "true";

    await expect(
      SendFriendRequest({ targetUid: "bob" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "App attestation required. Please update the app and try again.",
    });
  });

  test("creates matching incoming and outgoing request docs", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: true,
    });

    const result = await SendFriendRequest(
      {
        targetUid: "bob",
        email: "stale@example.com",
        displayName: "Outdated",
      },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({
      targetUid: "bob",
      email: "bob@example.com",
      displayName: "Bob",
    });
    expect(getFirestoreValue("users/bob/incomingRequests/alice")).toMatchObject({
      fromUserId: "alice",
      fromEmail: "alice@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
    });
    expect(getFirestoreValue("users/alice/outgoingRequests/bob")).toMatchObject({
      fromUserId: "alice",
      fromEmail: "alice@example.com",
      fromDisplayName: "Alice",
      toUserId: "bob",
      toEmail: "bob@example.com",
    });
  });

  test("accepts lookupToken as the preferred target identity input", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: true,
    });
    const lookupToken = createPeopleLookupToken({
      requesterUid: "alice",
      targetUid: "bob",
      email: "bob@example.com",
      now: Date.now(),
    });

    const result = await SendFriendRequest(
      {
        lookupToken,
      },
      { auth: { uid: "alice" } }
    );

    expect(result).toMatchObject({
      targetUid: "bob",
      email: "bob@example.com",
    });
  });

  test("rejects blocked targets", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addBlockedEdge("bob", "alice");

    await expect(
      SendFriendRequest({ targetUid: "bob" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "permission-denied",
    });
  });

  test("rejects users who are not accepting requests", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
      acceptsInvites: false,
    });

    await expect(
      SendFriendRequest({ targetUid: "bob" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "This person is not accepting new requests right now.",
    });
  });

  test("rejects duplicate or conflicting relationships", async () => {
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addFriendEdge("alice", "bob");

    await expect(
      SendFriendRequest({ targetUid: "bob" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "already-exists",
      message: "Already friends with this user",
    });

    resetHarness();
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addOutgoingRequestEdge("alice", "bob");

    await expect(
      SendFriendRequest({ targetUid: "bob" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "already-exists",
      message: "Friend request already sent",
    });

    resetHarness();
    mockGetUser.mockResolvedValue({
      email: "alice@example.com",
      displayName: "Alice",
    });
    addUserProfile("bob", {
      email: "bob@example.com",
      displayName: "Bob",
    });
    addIncomingRequestEdge("alice", "bob");

    await expect(
      SendFriendRequest({ targetUid: "bob" }, { auth: { uid: "alice" } })
    ).rejects.toMatchObject({
      code: "failed-precondition",
      message: "This user already sent you a friend request. Check the Requests tab.",
    });
  });
});
